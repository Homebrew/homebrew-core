class Anubis < Formula
  desc "Protect resources from scraper bots"
  homepage "https://anubis.techaro.lol"
  url "https://github.com/TecharoHQ/anubis/archive/refs/tags/v1.29.1.tar.gz"
  sha256 "4622632312abdb53166c6c798032a80d4fd04be34c3bf36e35961825e53832de"
  license "MIT"
  head "https://github.com/TecharoHQ/anubis.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7c3f94360cbab3417b224a25afebf7292b2b5820808084c31ce7b2553681990b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb65dfc6ab250c6eb705f0602198d3c53e485bda813fb4c5eb456eee86ea35ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6266658c612452b8671c28591b62de0da9bac5210f6ea347738eb7ccaaa2659b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a4376a6c9e8e976f3e3fd1bf1bd4db5ce93aa2584945a985a4f9d4d349dd15b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "46193df95a29211da2be572619fcb1ecec71e06b2c4d50aac65aaf2047ce1693"
    sha256 cellar: :any,                 x86_64_linux:      "c416c6a6613efcd13980d803e37c966dbf716518aeae1ba45b49a049da4e9538"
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
