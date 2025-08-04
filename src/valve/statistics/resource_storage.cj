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

public class ResourceStorage{
    private static let _counter:HashMap<String, RuleStorage> = HashMap<String, RuleStorage>()

    public static func getResourceCounter(resoureceName:String,ruleKey:String):HashMap<String, Any>{
        var resourceCounterOption = _counter.get(resoureceName)
        if(resourceCounterOption.isSome()){
            var ruleStorage:RuleStorage = resourceCounterOption.getOrThrow()
            return ruleStorage.getRuleCounter(ruleKey)
        }else{
            var resourceCounter = RuleStorage()
            _counter.add(resoureceName,resourceCounter)
            return resourceCounter.getRuleCounter(ruleKey)
        }
        return HashMap<String, Any>()
    }
}

class RuleStorage{
    private let _counter:HashMap<String, HashMap<String, Any>> = HashMap<String, HashMap<String, Any>>()   //key为规则id

    public func getRuleCounter(ruleKey:String):HashMap<String, Any>{
        var counterOption = _counter.get(ruleKey)
        if(counterOption.isSome()){
            return counterOption.getOrThrow()
        }else{
            var counter = HashMap<String, Any>()
            _counter.add(ruleKey,counter)
            return counter
        }
        return HashMap<String, Any>()
    }
}