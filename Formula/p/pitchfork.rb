class Pitchfork < Formula
  desc "CLI for managing daemons with a focus on developer experience"
  homepage "https://pitchfork.jdx.dev"
  url "https://github.com/jdx/pitchfork/archive/refs/tags/v2.41.0.tar.gz"
  sha256 "a4644ac05a91b035b3414950118b071329cd6a41649033afd65a36f15391021b"
  license "MIT"
  head "https://github.com/jdx/pitchfork.git", branch: "main"

  bottle do
    manifest_sha256 "f53859cee05492ac098f2194c0f6b5d676466f416c56175540f7bc1ef57e095c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "643c5be1e2a00634126ec9ec27a6d4a910443395613982dab1b7d1e13992d2b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b925d74b86b1ec1a4fda20498630a1a7fbb8eba63b0bf9c44157b219291f26a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0abb6282b74da73058b241d679939efd717b5007194c9d84e234b370fe7afa21"
    sha256 cellar: :any,                 arm64_linux:       "86a780ee0c85a8f85e3fa2db625c4f5beca53bfc9e8394d596ab5b8db5c8c3a3"
    sha256 cellar: :any,                 x86_64_linux:      "c7d8500f71edb9032cd874b23758fb3cef5eb6bc7d90b08844e4ca71b4cf0f86"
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
