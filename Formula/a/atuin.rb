class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  url "https://github.com/atuinsh/atuin/releases/download/v18.29.0/source.tar.gz"
  sha256 "c0d24bf2d9a6885be33b57a3c7ec878d82d697eabfb2eea9d2c2385cbcf8e938"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "3d58696bf561a317587a438d2a2d32ac6fa232e21eb7512ba9671b8488e9d4f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e48e82360a6f45fe871638417c4d7ffad2bee45e02ade5e2ba3e40df95d39156"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7bba88a3be61dc661558d200c87676b024d5b5debefd9e23be4518c98d3ba640"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "401a8793a66264cf21c0c4de8bcff9d62d13a76321239a79bbfb09c53ecd6b05"
    sha256 cellar: :any,                 arm64_linux:       "611c04251ec3e679f897f5374de866a02e1fa2467e3c3ab59db4e41c9518c6fd"
    sha256 cellar: :any,                 x86_64_linux:      "add11879588491f3e5439c8f43b8e81a76728ec73443d2b106551a02457406eb"
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # smolqlite's C++23 std::format needs std::to_chars (macOS 13.3+), but cc-rs
    # can fall back to an 11.0 deployment target
    ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version.to_s if OS.mac?

    system "cargo", "install", *std_cargo_args(path: "crates/atuin")

    generate_completions_from_executable(bin/"atuin", "gen-completion", "--shell",
                                                      shells: [:bash, :zsh, :fish, :pwsh])
  end

  service do
    run [opt_bin/"atuin", "daemon", "start"]
    keep_alive true
    log_path var/"log/atuin.log"
    error_log_path var/"log/atuin.log"
  end

  test do
    # or `atuin init zsh` to setup the `ATUIN_SESSION`
    ENV["ATUIN_SESSION"] = "random"
    assert_match "autoload -U add-zsh-hook", shell_output("#{bin}/atuin init zsh")
    assert shell_output("#{bin}/atuin history list").blank?
  end
end
