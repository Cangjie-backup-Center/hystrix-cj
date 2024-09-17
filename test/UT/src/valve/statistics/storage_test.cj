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
 
package valve.statistics

from std import time.*
from std import sync.*
from hystrix_cj import valve.statistics.*
@Test
class StorageTest{

    @TestCase
    func threadCounterTest():Unit{
        println("thread counter test")
        var storage1:Storage = Storage("resource","rule")
        storage1.threadCounter.put("key", "value1")
        var storage2:Storage = Storage("resource","rule")
        storage2.threadCounter.put("key", "value2")

        var storage1Value = (storage1.threadCounter.get("key").getOrThrow() as String).getOrThrow()
        println("storage1:${storage1Value}")

        var storage2Value = (storage2.threadCounter.get("key").getOrThrow() as String).getOrThrow()
        println("storage2:${storage2Value}")
    }


    @TestCase
    func resourceCounterTest():Unit{
        println("resource counter test")
        var storage1:Storage = Storage("resource","rule")
        storage1.resourceCounter.put("key", "value1")
        var storage2:Storage = Storage("resource","rule")
        storage2.resourceCounter.put("key", "value2")

        var storage1Value = (storage1.resourceCounter.get("key").getOrThrow() as String).getOrThrow()
        println("storage1:${storage1Value}")

        var storage2Value = (storage2.resourceCounter.get("key").getOrThrow() as String).getOrThrow()
        println("storage2:${storage2Value}")
    }
}