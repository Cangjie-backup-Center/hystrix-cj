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
 
package hystrix_cj.valve.config

import stdx.serialization.serialization.*
import stdx.encoding.json.*
import std.collection.*

class JsonConfigResource <: Serializable<JsonConfigResource>{
    var resource: Option<String> = Option<String>.None
    var tpsRule:Option<JsonConfigTpsRule> = Option<JsonConfigTpsRule>.None
    var threadsRule:Option<JsonConfigThreadsRule> = Option<JsonConfigThreadsRule>.None
    var callExceptionRule:Option<JsonConfigCallExceptionRule> = Option<JsonConfigCallExceptionRule>.None
    var averageResponseTimeRule:Option<JsonConfigAverageResponseTimeRule> = Option<JsonConfigAverageResponseTimeRule>.None
    
    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<String>>("resource", resource))
        .add(field<Option<JsonConfigTpsRule>>("tpsRule",tpsRule))
        .add(field<Option<JsonConfigThreadsRule>>("threadsRule",threadsRule))
        .add(field<Option<JsonConfigCallExceptionRule>>("callExceptionRule",callExceptionRule))
        .add(field<Option<JsonConfigAverageResponseTimeRule>>("averageResponseTimeRule",averageResponseTimeRule))
    }

    public static func deserialize(dm: DataModel): JsonConfigResource {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigResource()
        result.resource = Option<String>.deserialize(dms.get("resource"))
        result.tpsRule = Option<JsonConfigTpsRule>.deserialize(dms.get("tpsRule"))
        result.threadsRule = Option<JsonConfigThreadsRule>.deserialize(dms.get("threadsRule"))
        result.callExceptionRule = Option<JsonConfigCallExceptionRule>.deserialize(dms.get("callExceptionRule"))
        result.averageResponseTimeRule = Option<JsonConfigAverageResponseTimeRule>.deserialize(dms.get("averageResponseTimeRule"))
        return result
    }
}