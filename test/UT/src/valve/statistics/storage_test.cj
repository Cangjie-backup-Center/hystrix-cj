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