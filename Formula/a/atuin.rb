class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  url "https://github.com/atuinsh/atuin/releases/download/v18.29.0/source.tar.gz"
  sha256 "c0d24bf2d9a6885be33b57a3c7ec878d82d697eabfb2eea9d2c2385cbcf8e938"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "15cca733b8c140adfad5d8c60e89e5f547e51f4eeb5df748bf4b63ae5292ee0a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e793791d1c49892ca160838a2d3a74f4eb9f40e05e9a0d214bbcce48da9f2cda"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "748a3728317f21e2bc62049f7269a9e6473ad2bfae184487bb390f6fe50bdf81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b45ee39009ae58fa0c54ecafe1ad58f9fd5e6ebfa9766d77062f5563af33c39b"
    sha256 cellar: :any,                 arm64_linux:       "7dd60cbcac3b82a66b16fc12e047f7de3a6350bdf89bcbbba74400b5f4ccabb4"
    sha256 cellar: :any,                 x86_64_linux:      "1d7601874c2abd64ae78c4d3d6e3adca1b87b4359e71e2a5a4414003bc2e646b"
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
