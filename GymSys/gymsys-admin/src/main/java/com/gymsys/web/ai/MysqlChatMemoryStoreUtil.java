package com.gymsys.web.ai;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.gymsys.system.domain.SysChatMessage;
import com.gymsys.system.service.ISysChatMessageService;
import dev.langchain4j.data.message.ChatMessage;
import dev.langchain4j.data.message.ChatMessageDeserializer;
import dev.langchain4j.data.message.ChatMessageSerializer;
import dev.langchain4j.store.memory.chat.ChatMemoryStore;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.LinkedList;
import java.util.List;

/**
 * MySQL封装
 * 聊天消息(sys_chat_message表)的持久化存储接口
 */
@Component
public class MysqlChatMemoryStoreUtil implements ChatMemoryStore {

    @Autowired
    private ISysChatMessageService sysChatMessageService;

    @Override
    public List<ChatMessage> getMessages(Object memoryId) {
        Long mId = Long.valueOf(memoryId.toString());
        SysChatMessage chatMessage = sysChatMessageService.getOne(
                new LambdaQueryWrapper<SysChatMessage>().eq(SysChatMessage::getMemoryId, mId));
        if (chatMessage == null || chatMessage.getContent() == null) {
            return new LinkedList<>();
        }
        return ChatMessageDeserializer.messagesFromJson(chatMessage.getContent());
    }

    @Override
    public void updateMessages(Object memoryId, List<ChatMessage> messages) {
        Long mId = Long.valueOf(memoryId.toString());
        String content = ChatMessageSerializer.messagesToJson(messages);

        SysChatMessage chatMessage = sysChatMessageService.getOne(
                new LambdaQueryWrapper<SysChatMessage>().eq(SysChatMessage::getMemoryId, mId));

        if (chatMessage == null) {
            chatMessage = new SysChatMessage();
            chatMessage.setMemoryId(mId);
            chatMessage.setContent(content);
            sysChatMessageService.save(chatMessage);
        } else {
            chatMessage.setContent(content);
            sysChatMessageService.updateById(chatMessage);
        }
    }

    @Override
    public void deleteMessages(Object memoryId) {
        Long mId = Long.valueOf(memoryId.toString());
        sysChatMessageService.remove(
                new LambdaQueryWrapper<SysChatMessage>().eq(SysChatMessage::getMemoryId, mId));
    }
}
