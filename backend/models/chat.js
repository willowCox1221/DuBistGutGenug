function createChatMessage({
    conversationId,
    role,
    text,
    timestamp = new Date()
}) {
    return {
        conversationId,
        role,
        text,
        timestamp: new Date(timestamp)
    };
}

module.exports = {
    createChatMessage
};