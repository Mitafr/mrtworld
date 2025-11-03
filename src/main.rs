use std::fs::File;
use std::sync::Arc;

use mrtengine::Engine;
use mrtengine::renderer::Renderer;
use tracing_appender::non_blocking;
use tracing_subscriber::layer::SubscriberExt;
use tracing_subscriber::util::SubscriberInitExt;
use tracing_subscriber::{EnvFilter, fmt};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let _log_guard = setup_logging()?;
    let mut engine = Engine::default();
    engine.state.tileset = Some(Arc::new(image::open("./assets/tilesets/Sprite-0001.png")?));
    engine.add_system::<Renderer>();
    engine.run()?;
    Ok(())
}

fn setup_logging() -> Result<tracing_appender::non_blocking::WorkerGuard, Box<dyn std::error::Error>>
{
    let file_appender = File::create("mrtworld.log")?;
    let (file_writer, guard) = non_blocking(file_appender);

    let file_layer = fmt::layer().with_writer(file_writer).with_ansi(false);

    let console_layer = fmt::layer().with_writer(std::io::stdout).with_ansi(true);

    let env_filter = EnvFilter::builder()
        .with_default_directive(tracing::Level::INFO.into())
        .from_env_lossy();

    tracing_subscriber::registry()
        .with(env_filter)
        .with(file_layer)
        .with(console_layer)
        .try_init()?;
    Ok(guard)
}
