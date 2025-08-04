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


/**
    属性类，目前用于读宏的参数
 */
public class Property {
    private var _key: Option<String>
    private var _value: Option<String>
    public init() {
        _key = None
        _value = None
    }
    public init(key: Option<String>, value: Option<String>) {
        this._key = key
        this._value = value
    }
    public mut prop key: Option<String> {
        get() {
            return _key
        }
        set(value) {
            this._key = value
        }
    }
    public mut prop value: Option<String> {
        get() {
            return _value
        }
        set(value) {
            this._value = value
        }
    }
}