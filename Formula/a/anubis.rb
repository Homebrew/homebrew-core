class Anubis < Formula
  desc "Protect resources from scraper bots"
  homepage "https://anubis.techaro.lol"
  url "https://github.com/TecharoHQ/anubis/archive/refs/tags/v1.29.0.tar.gz"
  sha256 "d9d4d91a33ad7c1a3e62e7bed1f79ab47255ef112e6d53755c259d4add833dfd"
  license "MIT"
  head "https://github.com/TecharoHQ/anubis.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "19d0c48ac3f27fc208f08a1c6c9bf2fcc5e261eaf5dedfa4495bf95ddcf3c511"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bcc1aca8bb79017e0e01b2cb76d0fc43b2cae0abb056436fbcb5c2b326a41f20"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ad626352ea61933c5ff45a1eabdcc8298eb08ba5c78f02e6ea413fd02cdfee1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "01b3c75587153d1ad9cb998ec52592a0d82ca3e20757beff0789d76d6aab4ef4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a02474d7069f6d81512c98eef7572a972b2ad2c743185b520c81ded1887261ae"
    sha256 cellar: :any,                 x86_64_linux:      "4b614d88c39fe04dbc73728a40b3d003adf98a9e7725b2b058bfafd343ba4969"
  end

  depends_on "brotli" => :build
  depends_on "go" => :build
  depends_on "lld" => :build # for `wasm-ld`
  depends_on "node" => :build
  depends_on "rust" => :build
  depends_on "rust-wasm" => :build
  depends_on "zstd" => :build
  depends_on "webify" => :test

  on_macos do
    depends_on "bash" => :build # error: shopt: globstar: invalid shell option name on macos
  end

  allow_network_access! :test

  def fetch
    system "make", "deps"
  end

  def install
    ENV["CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_LINKER"] = "wasm-ld"
    ENV.append_to_rustflags "--sysroot #{HOMEBREW_PREFIX}"

    system "make", "assets"
    ldflags = "-X github.com/TecharoHQ/anubis.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/anubis"
  end

  test do
    webify_port = free_port
    anubis_port = free_port
    expected_robots_txt = <<~EOS.strip
      User-agent: *
      Disallow: /
    EOS

    with_test_process(formula_opt_bin("webify")/"webify", "-addr", ":#{webify_port}", "echo", "Homebrew") do
      with_test_process(bin/"anubis", "-bind", ":#{anubis_port}", "-target", "http://localhost:#{webify_port}",
                        "-serve-robots-txt", "-use-remote-address", "127.0.0.1") do
        output = shell_output("curl --silent --retry 5 --retry-connrefused http://localhost:#{anubis_port}")
        assert_match "Homebrew", output
        output = shell_output("curl --silent http://localhost:#{anubis_port}/robots.txt")
        assert_match expected_robots_txt, output
      end
    end
  end
end
