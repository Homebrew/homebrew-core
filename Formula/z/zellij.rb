class Zellij < Formula
  desc "Pluggable terminal workspace, with terminal multiplexer as the base feature"
  homepage "https://zellij.dev"
  url "https://github.com/zellij-org/zellij/archive/refs/tags/v0.46.2.tar.gz"
  sha256 "ddaa85dd6c8e773a1486ab27de85e3b9b87e7f2a068b8e9a9e06d38ee005cd85"
  license "MIT"
  head "https://github.com/zellij-org/zellij.git", branch: "main"

  bottle do
    manifest_sha256 "293712e08d60c47b5dd9e8ce6eedf332aa806b9dfddc373007f92cbe8a859e5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "084811f7c0207518f17b15547403b3e678159a06e3a2062faad6e078e346c82c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40f42d5144d2702fe2fa548d9e423a6227b08d731733cedf26154dfdba3b5a66"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "09dde3c6cbaf6131951acada77ba8341c83403ef97917307640c69c674204ff7"
    sha256 cellar: :any,                 arm64_linux:       "c1c6a1f8fc189e2a04c3f7ae2ee64de8b87aa93dfc49edaae9d986a3ff05688c"
    sha256 cellar: :any,                 x86_64_linux:      "44789d2991c6c6df0812c7481f6c599fc4782d589b0136d6e432a678a928f88c"
  end

  depends_on "rust" => :build

  uses_from_macos "curl"

  on_linux do
    depends_on "openssl@4" => :build
    depends_on "pkgconf" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    # Remove vendored_curl from default features
    features = %w[plugins_from_target web_server_capability terminal]
    system "cargo", "install", "--no-default-features", *std_cargo_args(features:)

    generate_completions_from_executable(bin/"zellij", "setup", "--generate-completion")
  end

  service do
    run [opt_bin/"zellij", "web"]
    keep_alive true
    environment_variables PATH: std_service_path_env
    log_path var/"log/zellij.log"
    error_log_path var/"log/zellij.log"
  end

  test do
    assert_match("keybinds", shell_output("#{bin}/zellij setup --dump-config"))
    assert_match("zellij #{version}", shell_output("#{bin}/zellij --version"))
  end
end
