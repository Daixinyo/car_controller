#!/usr/bin/env python3
import rclpy
from rclpy.node import Node
from geometry_msgs.msg import Twist

import asyncio
import json
import threading
from bless import BlessServer, GATTCharacteristicProperties, GATTAttributePermissions

# 💡 保持與手機端一致的 UUID
SERVICE_UUID = "12345678-1234-5678-1234-567812345678"
CHARACTERISTIC_UUID = "87654321-4321-4321-4321-876543210987"

class BLEReceiverNode(Node):

    def __init__(self):
        super().__init__('ble_receiver_node')
        
        # 建立 ROS2 Publisher，發布速度指令到 /cmd_vel 主題
        self.cmd_vel_pub = self.create_publisher(Twist, 'cmd_vel', 10)
        self.get_logger().info('ROS2 BLE 接收節點 (Bless 版) 已啟動...')

        # 啟動獨立執行緒跑非同步藍牙監聽
        self.ble_thread = threading.Thread(target=self.start_ble_server_thread, daemon=True)
        self.ble_thread.start()

    def start_ble_server_thread(self):
        """用於驅動 asyncio 藍牙事件迴圈的執行緒"""
        loop = asyncio.new_event_loop()
        asyncio.set_event_loop(loop)
        loop.run_until_complete(self.run_ble_server())

    async def run_ble_server(self):
        """建立並運行 BLE GATT 伺服器"""
        # 1. 初始化 Bless 伺服器並指定藍牙名稱
        server = BlessServer(name="ROS2_CAR_BLE")
        
        # 2. 定義手機寫入時的回呼函式 (Callback)
        def on_write(characteristic, value):
            self.ble_write_callback(value)

        server.write_request_callback = on_write

        # 3. 新增服務 (Service)
        await server.add_new_service(SERVICE_UUID)
        
        # 4. 新增特徵值 (Characteristic)，設定為可寫入
        await server.add_new_characteristic(
            SERVICE_UUID,
            CHARACTERISTIC_UUID,
            GATTCharacteristicProperties.write | GATTCharacteristicProperties.write_without_response,
            None,
            GATTAttributePermissions.writeable
        )
        
        # 5. 啟動伺服器廣播
        await server.start()
        self.get_logger().info("藍牙廣播中... 廣播名稱: ROS2_CAR_BLE")
        self.get_logger().info(f"Service UUID: {SERVICE_UUID}")
        
        # 保持藍牙伺服器常駐背景
        while rclpy.ok():
            await asyncio.sleep(1)

    def ble_write_callback(self, data: bytearray):
        """當 Flutter App 傳送純文字 "v,w" 時觸發"""
        try:
            # 1. 還原成字串 (例如 "0.2,0.0" 或 "-0.2,-0.2")
            message = data.decode('utf-8').strip()
            self.get_logger().info(f"收到藍牙純文字資料: {message}")

            # 2. 用逗號拆開數據
            parts = message.split(',')
            if len(parts) == 2:
                v = float(parts[0])  # 線速度
                w = float(parts[1])  # 角速度

                # 3. 封裝成 ROS2 Twist 訊息
                twist_msg = Twist()
                twist_msg.linear.x = v   
                twist_msg.angular.z = w  

                # 4. 發布至 /cmd_vel
                self.cmd_vel_pub.publish(twist_msg)
                self.get_logger().info(f"已成功發布 cmd_vel -> linear.x: {v}, angular.z: {w}")
            else:
                self.get_logger().error(f"資料格式不符 (非 v,w): {message}")

        except Exception as e:
            self.get_logger().error(f"處理藍牙資料時發生錯誤: {e}")

    
def main(args=None):
    rclpy.init(args=args)
    node = BLEReceiverNode()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()