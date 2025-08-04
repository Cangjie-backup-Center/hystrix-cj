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

import std.ast.*
import std.collection.*
import hystrix_cj.valve.constants.DefaultConstants

/**
   插码类，用于构造插入目标代码前后的语句
 */
public class InsertStatement {


    /*** 在目标代码前插入的语句，构造这样一段指令
    var valve_limiter_resourcelimiter = ResourceLimiter("def") 
    try { 
        valve_limiter_resourcelimiter.begin() 
        //目标代码
    */
    public func before(propertyOperator: PropertyOperator): ArrayList<Token> {
        let list: ArrayList<Token> = ArrayList<Token>()

        let resourceName = propertyOperator.getValueOrDefault("resource", DefaultConstants.DEFAULT_RESOURCE_NAME) //取资源名
        list.add(Token(TokenKind.NL))
        list.add(Token(TokenKind.VAR)) //var 
        list.add(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter")) //变量名
        list.add(Token(TokenKind.ASSIGN))      //=
        list.add(Token(TokenKind.IDENTIFIER, "ResourceLimiter"))    //类型
        list.add(Token(TokenKind.LPAREN))                         // （
        list.add(Token(TokenKind.STRING_LITERAL, resourceName))  // 资源名称 ResourceLimiter类 init函数的参数
        list.add(Token(TokenKind.RPAREN))                // ）
        list.add(Token(TokenKind.NL)) 
        list.add(Token(TokenKind.TRY))                // try
        list.add(Token(TokenKind.LCURL))               // {
        list.add(Token(TokenKind.NL))

        list.add(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter"))    //变量名
        list.add(Token(TokenKind.DOT, "."))                          // .  点操作符
        list.add(Token(TokenKind.IDENTIFIER, "begin"))            //begin函数
        list.add(Token(TokenKind.LPAREN))           //(
        list.add(Token(TokenKind.RPAREN))           // )
        list.add(Token(TokenKind.NL))
        return list
    }

    /*** 插入到目标代码后台，构造这样一段指令
    } catch(e: BlockException) { 
        throw e                 
    } finally { 
        valve_limiter_resourcelimiter.close() 
    } 
    */
    public func after(propertyOperator: PropertyOperator): ArrayList<Token> {
        let list: ArrayList<Token> = ArrayList<Token>()
        list.add(Token(TokenKind.RCURL)) //}
        list.add(Token(TokenKind.CATCH)) //catch
        list.add(Token(TokenKind.LPAREN)) //(
        list.add(Token(TokenKind.IDENTIFIER, "blockException")) // blockException
        list.add(Token(TokenKind.COLON)) // 冒号
        list.add(Token(TokenKind.IDENTIFIER, "BlockException")) //Exception     
        list.add(Token(TokenKind.RPAREN)) // )
        list.add(Token(TokenKind.LCURL)) // {
        list.add(Token(TokenKind.NL))
        if (propertyOperator.getValueOrNone("fallback").isSome()) { //处理降级
            var functionName = propertyOperator.getValueOrNone("fallback").getOrThrow()
            if(functionName.contains(".")){
                let funCall:Array<String> = functionName.split(".",2,removeEmpty:true)
                let className=funCall[0]
                let methodName=funCall[1]
                list.add(Token(TokenKind.RETURN, "return")) //return                  // return
                list.add(Token(TokenKind.IDENTIFIER, className))
                list.add(Token(TokenKind.DOT, ".")) 
                list.add(Token(TokenKind.IDENTIFIER, methodName))
                list.add(Token(TokenKind.LPAREN)) //括号
                list.add(Token(TokenKind.RPAREN))
            }else{
                list.add(Token(TokenKind.RETURN, "return")) //return                  // return
                list.add(Token(TokenKind.IDENTIFIER, functionName)) // 函数名           //取宏属性配置的函数名
                list.add(Token(TokenKind.LPAREN)) //括号
                list.add(Token(TokenKind.RPAREN))
            }
        } else if (propertyOperator.getValueOrNone("fallbackFunc").isSome()) { //因为开始设计时，打算支持一种 fallbackExpression
            var functionName = propertyOperator.getValueOrNone("fallbackFunc").getOrThrow()
            if(functionName.contains(".")){
                let funCall:Array<String> = functionName.split(".",2,removeEmpty:true)
                let className=funCall[0]
                let methodName=funCall[1]
                list.add(Token(TokenKind.RETURN, "return")) //return                  // return
                list.add(Token(TokenKind.IDENTIFIER, className))
                list.add(Token(TokenKind.DOT, ".")) 
                list.add(Token(TokenKind.IDENTIFIER, methodName))
                list.add(Token(TokenKind.LPAREN)) //括号
                list.add(Token(TokenKind.RPAREN))
            }else{
                list.add(Token(TokenKind.RETURN, "return")) //return                  // return
                list.add(Token(TokenKind.IDENTIFIER, functionName)) // 函数名           //取宏属性配置的函数名
                list.add(Token(TokenKind.LPAREN)) //括号
                list.add(Token(TokenKind.RPAREN))
            }
        } else { //没有配置降级函数，抛出 BlockException异常
            list.add(Token(TokenKind.THROW, "throw")) //throw
            list.add(Token(TokenKind.IDENTIFIER, "blockException")) // e
        }

        list.add(Token(TokenKind.NL))
        list.add(Token(TokenKind.RCURL)) // }
        list.add(Token(TokenKind.CATCH)) //catch
        list.add(Token(TokenKind.LPAREN)) //(
        list.add(Token(TokenKind.IDENTIFIER, "otherException")) // blockException
        list.add(Token(TokenKind.COLON)) // 冒号
        list.add(Token(TokenKind.IDENTIFIER, "Exception")) //Exception     
        list.add(Token(TokenKind.RPAREN)) // )
        list.add(Token(TokenKind.LCURL)) // {
        list.add(Token(TokenKind.NL))
        list.add(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter"))    //变量名
        list.add(Token(TokenKind.DOT, "."))                          // .  点操作符
        list.add(Token(TokenKind.IDENTIFIER, "fail"))            //begin函数
        list.add(Token(TokenKind.LPAREN))           //(
        list.add(Token(TokenKind.IDENTIFIER, "otherException"))
        list.add(Token(TokenKind.RPAREN))           // ) 
        list.add(Token(TokenKind.NL))
        list.add(Token(TokenKind.THROW, "throw")) //throw
        list.add(Token(TokenKind.IDENTIFIER, "otherException")) // e
        list.add(Token(TokenKind.NL))
        list.add(Token(TokenKind.RCURL)) //}
        list.add(Token(TokenKind.FINALLY, "finally")) //finally
        list.add(Token(TokenKind.LCURL)) //{
        list.add(Token(TokenKind.NL))
        list.add(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter")) //valve_limiter_resourcelimiter变量
        list.add(Token(TokenKind.DOT, ".")) // .操作符
        list.add(Token(TokenKind.IDENTIFIER, "close")) //close 函数名
        list.add(Token(TokenKind.LPAREN)) // （
        list.add(Token(TokenKind.RPAREN)) //  ）
        list.add(Token(TokenKind.NL))
        list.add(Token(TokenKind.RCURL))
        list.add(Token(TokenKind.NL))
        return list
    }
}