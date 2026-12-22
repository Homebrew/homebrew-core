class Pitchfork < Formula
  desc "CLI for managing daemons with a focus on developer experience"
  homepage "https://pitchfork.jdx.dev"
  url "https://github.com/jdx/pitchfork/archive/refs/tags/v2.40.0.tar.gz"
  sha256 "180a8e0bef59cc1ad4b8748f9f42abe7cc6e2afae84d5a00fe9b14ef4df89453"
  license "MIT"
  head "https://github.com/jdx/pitchfork.git", branch: "main"

  bottle do
    manifest_sha256 "7e46cd74af1436640831e1b2c4f67450e31f98b1025ec9456bdf977c236a2f8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a25a2c85994702d89656c4465ba544a5116a0c18764f9881ff48f96559ea58f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ea7874c966068e0f4a0df0bd70dec78071060f771f0d864b578f2ce5a025d78"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d57971898029f477c21fc2f5318dc1e33cc5f32f07a4cd82db3dd615b0eb03c6"
    sha256 cellar: :any,                 arm64_linux:       "1c11ce91ca4f3c547f5d758627a3919a7057da5af981b60e2348c3553167e9de"
    sha256 cellar: :any,                 x86_64_linux:      "2ba2ffa01377d33fb8508bc585bdfc7c8892a34ae05f03b01063d9b68d4b95c2"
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
    with_test_process(bin/"pitchfork", "supervisor", "run", "--web-port", port.to_s) do
      sleep 1
      assert_match "<title>Pitchfork</title>", shell_output("curl -s http://127.0.0.1:#{port}")
    end
  end
end
