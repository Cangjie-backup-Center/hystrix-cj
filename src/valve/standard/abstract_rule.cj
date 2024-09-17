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

package valve.standard

import valve.constants.DefaultConstants

/**
所有规则类的父类
*/
public abstract class AbstractRule {
    protected var _resource: String   //资源名称
    protected var _ruleKey: String    //规则key
    protected var _mainSwitch: Bool    //总阀门，这个为true时继续判断限流规则，为false时直接阻断

    public init(){
        _resource= DefaultConstants.DEFAULT_RESOURCE_NAME
        _ruleKey = DefaultConstants.DEFAULT_RULE_KEY
        _mainSwitch = true
    }
    public mut prop resource:String{
        get() {
            return _resource
        }

        set(value) {
            this._resource = value
        }
    }
    public mut prop ruleKey:String{
        get() {
            return _ruleKey
        }

        set(value) {
            this._ruleKey = value
        }
    }
    public mut prop mainSwitch:Bool{
        get() {
            return _mainSwitch
        }

        set(value) {
            this._mainSwitch = value
        }
    }
    public open func toString():String{
        return "{resource:\"${_resource}\", mainSwitch:${_mainSwitch}}"
    }
}
