#ifndef LAB_MD5_H
#define LAB_MD5_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief 计算给定数据的 MD5 摘要
 * * @param initial_msg 指向输入数据的指针
 * @param initial_len 输入数据的字节长度
 * @param digest      指向 16 字节缓冲区的指针，用于存储生成的摘要
 */
void md5(const uint8_t *initial_msg, size_t initial_len, uint8_t *digest);

#ifdef __cplusplus
}
#endif

#endif // LAB_MD5_H
