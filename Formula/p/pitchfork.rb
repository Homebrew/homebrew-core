class Pitchfork < Formula
  desc "CLI for managing daemons with a focus on developer experience"
  homepage "https://pitchfork.jdx.dev"
  url "https://github.com/jdx/pitchfork/archive/refs/tags/v2.42.0.tar.gz"
  sha256 "78698382c09da6aeb178461bf09794877dbfd01c941fb97c1de41b18b258d067"
  license "MIT"
  head "https://github.com/jdx/pitchfork.git", branch: "main"

  bottle do
    manifest_sha256 "4f79b874f51abc67f1b946c03d35c30a6d01bdc239f61aa1f433289a350fa344"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31dd95b21ed109e5bfba335c3a5cff2c66f12bcdfd16b70435cd4d1b5fccd939"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93844d7a5b46acdfdd9568f36fba83853b4918586f817a5f25a9efec411d9077"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca41e784e6eaf05007219862fbc8b6cfbee236bb31b6363731e2443fe30c70c8"
    sha256 cellar: :any,                 arm64_linux:       "c89eb37cc0b1ff6b2b93cca34bda89db50d62b88a1ac5ccf355bf47c49c17d17"
    sha256 cellar: :any,                 x86_64_linux:      "91f9dfab49a4de19d0b8c4a47ad35b318e5fef705674ab7626ea03d433242562"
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
