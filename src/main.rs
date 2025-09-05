use teloxide::prelude::*;
use std::sync::LazyLock;

static NEW_PREFIX: LazyLock<String> = LazyLock::new(|| {
    std::env::var("NEW_PREFIX").expect("BUG: NEW_PREFIX not in env").to_string()
});

#[tokio::main]
async fn main() {
    dotenv::dotenv().ok();
    pretty_env_logger::init();
    log::info!("Starting the k9mail-link bot");

    let bot = Bot::from_env();

    teloxide::repl(bot, |bot: Bot, msg: Message| async move {
        if let Some(text) = msg.text() && let Some(rest) = text.strip_prefix("https://localhost/") {
            bot.send_message(msg.chat.id, format!("{}{}", NEW_PREFIX.as_str(), rest.trim())).await?;
        }
        Ok(())
    })
    .await;
}
