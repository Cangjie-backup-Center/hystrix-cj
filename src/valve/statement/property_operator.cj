/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package hystrix_cj.valve.statement

import std.collection.*

/**
辅助操作Property的类
*/
public class PropertyOperator {
    private var _propertys: ArrayList<Property>
    public init() {
        this._propertys = ArrayList<Property>()
    }
    public init(propertys: ArrayList<Property>) {
        this._propertys = propertys
    }
    public mut prop propertys: ArrayList<Property> {
        get() {
            return _propertys
        }
        set(value) {
            this._propertys = value
        }
    }
    //判断Property列表中是否存在指定的key
    public func hasKey(key: String): Bool {
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key) {
                return true
            }
        }
        return false
    }
    //判断Property列表中是否存在指定的key
    public func hasKey(key: Option<String>): Bool {
        if (!key.isSome()) {
            return false
        }
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key.getOrThrow()) {
                return true
            }
        }
        return false
    }
    //按key获取value，如果key不存在则返回None
    public func getValueOrNone(key: Option<String>): Option<String> {
        if (!key.isSome()) {
            return None
        }
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key.getOrThrow()) {
                return p.value
            }
        }

        return None
    }
    //按key获取value，如果key不存在则返回指定的默认值
    public func getValueOrDefault(key: Option<String>, defaultValue: String): String {
        if (!key.isSome()) {
            return defaultValue
        }
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key.getOrThrow()) {
                return p.value.getOrThrow()
            }
        }
        return defaultValue
    }
}