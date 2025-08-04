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
 
macro package hystrix_cj.valve.surround

import std.ast.*
import std.collection.*
import hystrix_cj.valve.statement.*
import hystrix_cj.valve.limiter.*

/**
资源限流的宏
使用方式：在需要进行资源保护的函数上添加
@ProtectedResrouce[resource="fallback",fallback="def"]      name为限流RuleManager内添加的规则的resource名称，如不配置则为default。fallback为降级函数，可不配置

如使用默认资源名称并且不配置降级函数 @ProtectedResrouce[]  ，根据仓颉语言规则 [] 不可省略

*/
public macro ProtectedResrouce(attrTokens: Tokens, input: Tokens): Tokens {
    var annArgs: ArrayList<Property> = TokenTools.astToProperty(attrTokens) //解析宏的属性
    var propertyOperator = PropertyOperator(annArgs) //属性的辅助操作类

    let statement: InsertStatement = InsertStatement() //用于拼接环绕目标代码的语句
    var tokenList: ArrayList<Token> = TokenTools.tokenToArrayList(input) //把 Tokens 转为ArrayList以便操作插入语句

    var firstLcurl: Int64 = TokenTools.findFirstToken(tokenList, TokenKind.LCURL) //找到函数的第一个 { 符号的位置
    if (-1 != firstLcurl) {
        tokenList.add( all:statement.before(propertyOperator), at:(firstLcurl + 1)) //在原始代码前插入
    }
    var lastRcurl: Int64 = TokenTools.findLastToken(tokenList, TokenKind.RCURL)
    if (-1 != firstLcurl && -1 != lastRcurl) {
        tokenList.add(all:statement.after(propertyOperator), at:lastRcurl) //在原始代码后插入
    }

    let resTokens = Tokens(tokenList)
    return resTokens
}



class TokenTools {
    //把Tokens数据类型转为ArrayList以便做插入，Tokens类型目前支持的操作太少
    public static func tokenToArrayList(tokens: Tokens): ArrayList<Token> {
        var tokenList: ArrayList<Token> = ArrayList<Token>()

        for (i in 0..tokens.size) {
            var token: Token = tokens[i]
            tokenList.add(token)
        }

        return tokenList
    }

    //查找第一个指定类型的token，主要用于查找函数体的第一个 { 号
    public static func findFirstToken(list: ArrayList<Token>, kind: TokenKind): Int64 {
        for (i in 0..list.size) {
            var token: Token = list[i]
            if (token.kind == kind) {
                return Int64(i)
            }
        }
        return -1
    }
    
    //查找最后一个指定类型的token，主要用于查找函数体的最后一个 }号
    public static func findLastToken(list: ArrayList<Token>, kind: TokenKind): Int64 {
        var pos = -1
        for (i in 0..list.size) {
            var token: Token = list[i]
            if (token.kind == kind) {
                pos = i
            }
        }
        return Int64(pos)
    }
    //将Tokens转为 ArrayList<Property>类型，用于读取宏的 key=value,key=value 格式参数
    public static func astToProperty(attrTokens: Tokens): ArrayList<Property> {
        var configGroup: ArrayList<ArrayList<Token>> = ArrayList<ArrayList<Token>>()
        var propertys: ArrayList<Property> = ArrayList<Property>()

        var tmp: ArrayList<Token> = ArrayList<Token>()
        for (i in 0..attrTokens.size) { // 分隔参数
            var token: Token = attrTokens[i]
            if (TokenKind.COMMA == token.kind) {
                configGroup.add(tmp)
                tmp = ArrayList<Token>()
                continue
            }

            if (TokenKind.COMMA != token.kind) {
                tmp.add(token)
            }

            if (i == attrTokens.size - 1) {
                configGroup.add(tmp)
                tmp = ArrayList<Token>()
            }
        }

        for (i in 0..configGroup.size) {
            var iterm: ArrayList<Token> = configGroup[i]

            if (3 == iterm.size) {
                if (TokenKind.IDENTIFIER == iterm[0].kind && TokenKind.ASSIGN == iterm[1].kind) {
                    var key: String = iterm[0].value
                    var value: String = iterm[2].value
                    var p: Property = Property(key, value)
                    propertys.add(p)
                }
            } else if (1 == iterm.size) {
                if (TokenKind.IDENTIFIER == iterm[0].kind) {
                    var key: String = iterm[0].value
                    var p: Property = Property(Some(key), None)
                    propertys.add(p)
                }
            }
        }

        return propertys
    }
}


