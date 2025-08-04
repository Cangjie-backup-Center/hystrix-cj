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

package hystrix_cj.valve.processors

import std.collection.*

import hystrix_cj.valve.processors.threads.ThreadsProcessor
import hystrix_cj.valve.processors.tps.TPSProcessor
import hystrix_cj.valve.standard.*
import hystrix_cj.valve.processors.call_exception.CallExceptionProcessor
import hystrix_cj.valve.processors.average_response_time.AverageResponseTimeProcessor

public class ProcessingManager{
    // key为规则rule_key, value为处理类
    private static var _ruleProcessorMap: HashMap<String,ProcessorInterface> = HashMap<String,ProcessorInterface>()

    static init(){
        addProcessor(ThreadsProcessor.THREADS_RULE_KEY,ThreadsProcessor.instance())
        addProcessor(TPSProcessor.RULE_KEY_TPS,TPSProcessor.instance())
        addProcessor(CallExceptionProcessor.RULE_KEY_CALL_EXCEPTION,CallExceptionProcessor.instance())
        addProcessor(AverageResponseTimeProcessor.RULE_KEY_AVERAGE_RESPONSE_TIME,AverageResponseTimeProcessor.instance())
    }

    public static func addProcessor(ruleKey:String,processor:ProcessorInterface){
        _ruleProcessorMap.add(ruleKey,processor)
    }
    
    public static func ruleProcessorMapping(ruleKey :String):Option<ProcessorInterface>{
        var processor = _ruleProcessorMap.get(ruleKey)
        return processor
    }
}