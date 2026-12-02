class Pitchfork < Formula
  desc "CLI for managing daemons with a focus on developer experience"
  homepage "https://pitchfork.jdx.dev"
  url "https://github.com/jdx/pitchfork/archive/refs/tags/v2.37.0.tar.gz"
  sha256 "5c6be8c3601ab2e5739d0e2f82d88b449976d08b4e3148e087e5c785c5e87eb3"
  license "MIT"
  head "https://github.com/jdx/pitchfork.git", branch: "main"

  bottle do
    manifest_sha256 "bb3d6f3a1c87cd88fed12d04dcab432f76504b9e81335ee258f4aaf5f6acf246"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ccef33083a3ae1efb32c5d82fbd2a2e4ce4fb6542763f0e8cda30b7f3554c2a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02011b4f8ad80bcf648679a8df91091a49d3cd06ccaa08b4118fbd1d75534213"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "757fcbad1ad59cac9fa76e84be6791200b6388ca2089d20c2fe6367a8e354f10"
    sha256 cellar: :any,                 arm64_linux:       "46292ac9b5d0c3c78606e176448a7ca4b66ee145c406615bf98fc61d8e7bc849"
    sha256 cellar: :any,                 x86_64_linux:      "d4ab12e84678fd237605cb4df30513635b3729547352eaf9706cdad12d85fbe7"
  end

  depends_on "node" => :build
  depends_on "pnpm" => :build
  depends_on "rust" => :build
  depends_on "usage"

  allow_network_access! :test

  def fetch
    cd "ui" do
      system "pnpm", "fetch"
    end
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    cd "ui" do
      system "pnpm", "--offline", "install", "--frozen-lockfile"
      system "pnpm", "build"
    end

    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"pitchfork", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pitchfork --version")

    system bin/"pitchfork", "daemons", "add", "brewtest", "--run", "echo brewed", "--ready-output", "brewed"
    config = (testpath/"pitchfork.toml").read
    assert_match 'run = "echo brewed"', config
    assert_match 'ready_output = "brewed"', config

    port = free_port
    pid = spawn bin/"pitchfork", "supervisor", "run", "--web-port", port.to_s
    sleep 1
    assert_match "<title>Pitchfork</title>", shell_output("curl -s http://127.0.0.1:#{port}")
  ensure
    Process.kill("TERM", pid) if pid
  end
end
