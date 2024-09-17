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

package valve.config

from encoding import xml.XmlParser
from encoding import xml.XmlElement
from encoding import xml.XmlException
from encoding import xml.XmlAttr
from std import fs.*
from std import log.*
from std import collection.ArrayList
from std import convert.Parsable
from std import console.Console
import valve.processors.average_response_time.AverageResponseTimeRule
import valve.processors.call_exception.CallExceptionRule
import valve.processors.threads.ThreadsRule
import valve.processors.tps.TpsRule
import valve.standard.AbstractRule


public class XmlRulesParser {
    private static let logger: SimpleLogger = SimpleLogger("RuleManager", LogLevel.INFO, Console.stdOut)   //这里日志名称保持和RuleManager一致

    public func parse(configFilePath: String): ArrayList<AbstractRule> {
        let rules = ArrayList<AbstractRule>()
        if (let Some(rootElement) <- getRootElement(configFilePath)) {
            let children = rootElement.childrenElements
            for (child in children) {
                if (let Some(rule) <- parseRule(child)) {
                    rules.append(rule)
                }
            }
        }
        return rules
    }

    private func parseRule(element: XmlElement): Option<AbstractRule> {
        match (element.name) {
            case "tpsRule" => parseTpsRule(element)
            case "threadsRule" => parseThreadsRule(element)
            case "callExceptionRule" => parseCallExceptionRule(element)
            case "averageResponseTimeRule" => parseAverageResponseTimeRule(element)
            case _ => None<AbstractRule>
        }
    }

    private func parseTpsRule(element: XmlElement): TpsRule {
        let tpsRule = TpsRule()
        for (attribute in element.attributes) {
            match (attribute.name) {
                case "resource" =>
                    let resource = attribute.content
                    tpsRule.resource = resource
                case "mainSwitch" =>
                    let mainSwitch = Bool.parse(attribute.content)
                    tpsRule.mainSwitch = mainSwitch
                case "statisticalSecond" =>
                    let statisticalSecond = Int64.parse(attribute.content)
                    tpsRule.statisticalSecond = statisticalSecond
                case "count" =>
                    let count = Int64.parse(attribute.content)
                    tpsRule.count = count
                case _ => { => }
            }
        }
        return tpsRule
    }

    private func parseThreadsRule(element: XmlElement): ThreadsRule {
        let threadsRule = ThreadsRule()
        for (attribute in element.attributes) {
            match (attribute.name) {
                case "resource" =>
                    let resource = attribute.content
                    threadsRule.resource = resource
                case "mainSwitch" =>
                    let mainSwitch = Bool.parse(attribute.content)
                    threadsRule.mainSwitch = mainSwitch
                case "maxThreads" =>
                    let maxThreads = Int64.parse(attribute.content)
                    threadsRule.maxThreads = maxThreads
                case _ => { => }
            }
        }
        return threadsRule
    }

    private func parseCallExceptionRule(element: XmlElement): CallExceptionRule {
        let callExceptionRule = CallExceptionRule()
        for (attribute in element.attributes) {
            match (attribute.name) {
                case "resource" =>
                    let resource = attribute.content
                    callExceptionRule.resource = resource
                case "mainSwitch" =>
                    let mainSwitch = Bool.parse(attribute.content)
                    callExceptionRule.mainSwitch = mainSwitch
                case "statisticalSecond" =>
                    let statisticalSecond = Int64.parse(attribute.content)
                    callExceptionRule.statisticalSecond = statisticalSecond
                case "count" =>
                    let count = Int64.parse(attribute.content)
                    callExceptionRule.count = count
                case "durationSecond" =>
                    let durationSecond = Int64.parse(attribute.content)
                    callExceptionRule.durationSecond = durationSecond
                case _ => { => }
            }
        }
        return callExceptionRule
    }

    private func parseAverageResponseTimeRule(element: XmlElement): AverageResponseTimeRule {
        let averageResponseTimeRule = AverageResponseTimeRule()
        for (attribute in element.attributes) {
            match (attribute.name) {
                case "resource" =>
                    let resource = attribute.content
                    averageResponseTimeRule.resource = resource
                case "mainSwitch" =>
                    let mainSwitch = Bool.parse(attribute.content)
                    averageResponseTimeRule.mainSwitch = mainSwitch
                case "statisticalSecond" =>
                    let statisticalSecond = Int64.parse(attribute.content)
                    averageResponseTimeRule.statisticalSecond = statisticalSecond
                case "avgTimeMillisecond" =>
                    let avgTimeMillisecond = Int64.parse(attribute.content)
                    averageResponseTimeRule.avgTimeMillisecond = avgTimeMillisecond
                case "minRequest" =>
                    let minRequest = Int64.parse(attribute.content)
                    averageResponseTimeRule.minRequest = minRequest
                case "durationSecond" =>
                    let durationSecond = Int64.parse(attribute.content)
                    averageResponseTimeRule.durationSecond = durationSecond
                case _ => { => }
            }
        }
        return averageResponseTimeRule
    }

    private func getRootElement(configFilePath: String): Option<XmlElement> {
        let path = Path(configFilePath)
        if (File.exists(path)) {
            let content = getContent(path)
            let xmlParser = XmlParser()
            let rootElement = xmlParser.parse(content)
            return rootElement
        }else{
            logger.error("The configuration file does not exist: "+ configFilePath)
        }

        return None<XmlElement>
    }

    private func getContent(path: Path): String {
        let contentBytes = File.readFrom(path)
        return String.fromUtf8(contentBytes)
    }
}
