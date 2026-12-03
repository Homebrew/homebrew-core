class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  url "https://github.com/atuinsh/atuin/releases/download/v18.26.0/source.tar.gz"
  sha256 "65e6519b521220976867d5dedd00b38ba1fdf6a5109ade08c4225d62b3ec344a"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "5f108495b0aba78d205c27832de09d4d1f0fa428c0814dd1a5c393b000a83343"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b104f2abb3d7714c4ba5485826d0d56b44f9e1dc0005adbcc5e33c7f4764e50b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "16ec91f9374d68ece6aa750047dcd1f19d471fb844d1dd53619aeb4625eef544"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0906e41910471bbc2646e413fa66b13e1534bf05883f1e535fac44ee687d5c6c"
    sha256 cellar: :any,                 arm64_linux:       "f9a50d09b40bbf2a911a3afe04e018972ed44acf6bfa8a7e410a6e2c4c3e7ac7"
    sha256 cellar: :any,                 x86_64_linux:      "5ac5fe761aed1396ac331c511fb737d4868e0269f7519273dd6bff9502a356f2"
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
