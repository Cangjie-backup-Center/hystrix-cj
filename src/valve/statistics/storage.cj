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

package hystrix_cj.valve.statistics

import std.sync.*
import std.collection.*

/**
用于限流判定的统计数据
*/
public class Storage {
    private var _threadCounter: HashMap<String, Any>   // 用于存储有效范围为本线程当前资源的数据，例如函数进入的时间戳
    //private var _simpleResourceCounter: HashMap<String, AtomicInt64>   // 用于存储有效范围为当前资源的数据
    private var _resourceCounter: HashMap<String, Any>   // 用于存储有效范围为当前资源的数据

    public static const DEFAULT_KEY = "DEFAULT_KEY"

    public init(resourceName: String,ruleKey:String) {
        _threadCounter = HashMap<String, Any>()
        _resourceCounter = ResourceStorage.getResourceCounter(resourceName,ruleKey)
    }

    public mut prop threadCounter: HashMap<String, Any> {
        get() {
            return this._threadCounter
        }
        set(value) {
            this._threadCounter = value
        }
    }

    public mut prop resourceCounter: HashMap<String, Any> {
        get() {
            return this._resourceCounter
        }
        set(value) {
            this._resourceCounter = value
        }
    }

    public mut prop threadDefaultCounter: Option<Any> {
        get() {
            return this._threadCounter[DEFAULT_KEY]
        }
        set(value) {
            this._threadCounter.add(DEFAULT_KEY, value)
        }
    }

    public mut prop resourceDefaultCounter: Option<Any> {
        get() {
            return this._resourceCounter[DEFAULT_KEY]
        }
        set(value) {
            this._resourceCounter.add(DEFAULT_KEY, value)
        }
    }

    public func getResourceSimpleIntCounter(defaultValue!: AtomicInt64 = AtomicInt64(0)): AtomicInt64 {
        var optionValue = this._resourceCounter.get(DEFAULT_KEY)
        if (optionValue.isNone()) {
            this._resourceCounter.add(DEFAULT_KEY, defaultValue)
            return defaultValue
        } else {
            let value = (optionValue.getOrThrow() as AtomicInt64)
            return value.getOrThrow()
        }
    }

    public func getResourceSimpleSlidingWindow(defaultValue!: SlidingWindow = SlidingWindow()): SlidingWindow {
        var optionValue = this._resourceCounter.get(DEFAULT_KEY)
        if (optionValue.isNone()) {
            this._resourceCounter.add(DEFAULT_KEY, defaultValue)
            return defaultValue
        } else {
            let value = (optionValue.getOrThrow() as SlidingWindow)
            return value.getOrThrow()
        }
    }
}
