class Pitchfork < Formula
  desc "CLI for managing daemons with a focus on developer experience"
  homepage "https://pitchfork.jdx.dev"
  url "https://github.com/jdx/pitchfork/archive/refs/tags/v2.39.0.tar.gz"
  sha256 "50c08ce5436061ce232190655db5c4f4c8784345b06942fe66166ac5e7e51c73"
  license "MIT"
  head "https://github.com/jdx/pitchfork.git", branch: "main"

  bottle do
    manifest_sha256 "b29305018dcf40e8427e72df9ed55b549567f698a41b249ab5a1a1c96a58bf0c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "145c3218f2d299ab01ecd5419171b46c98db8e93e42dc3fc43fdbc3ecb36f9f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dea46608b85c810902a1d03e9490b850601adf8eaead46eff09ba3e1668e25a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bb6f062adec0b8672ae46455ea43f7c5fd788b3a62ebc2c55d74d17c25f65769"
    sha256 cellar: :any,                 arm64_linux:       "daf8092a3c17c6c3d8e3a63b5b11b45d28c947643ef6fce0bb48acf70e9ffe0f"
    sha256 cellar: :any,                 x86_64_linux:      "476bcfd25aa34e30483e3411cd69e3691f369f0b4b53541771d101bd5af02873"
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
