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

class JsonConfigAverageResponseTimeRule <: Serializable<JsonConfigAverageResponseTimeRule>{
    var statisticalSecond: Option<Int64>=60
    var avgTimeMillisecond: Option<Int64>=1000
    var minRequest: Option<Int64>=100
    var durationSecond: Option<Int64>=30

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<Int64>>("statisticalSecond", statisticalSecond))
        .add(field<Option<Int64>>("avgTimeMillisecond", avgTimeMillisecond))
        .add(field<Option<Int64>>("minRequest", minRequest))
        .add(field<Option<Int64>>("durationSecond", durationSecond))
    }

    public static func deserialize(dm: DataModel): JsonConfigAverageResponseTimeRule {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigAverageResponseTimeRule()
        result.statisticalSecond = Option<Int64>.deserialize(dms.get("statisticalSecond"))
        result.avgTimeMillisecond = Option<Int64>.deserialize(dms.get("avgTimeMillisecond"))
        result.minRequest = Option<Int64>.deserialize(dms.get("minRequest"))
        result.durationSecond = Option<Int64>.deserialize(dms.get("durationSecond"))
        return result
    }
}