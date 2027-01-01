class Litra < Formula
  desc "Control Logitech Litra lights from the command-line"
  homepage "https://github.com/timrogers/litra-rs"
  url "https://github.com/timrogers/litra-rs/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "e38b4e012ca3de7a4c67fa4a6c84c9d83b5a9b7b9a32793ac7711794c5da6bbc"
  license "MIT"
  head "https://github.com/timrogers/litra-rs.git", branch: "main"

  bottle do
    manifest_sha256 "be6f1e121e2896f4f5280337933a3743e04e34238858c7080a678d99e93f3aef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d9ce65afd94fda7a9d5c1cb84118aa0d1296c2e13ea1079053a828748b27fb4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e609f94f196dcbec7383582f376d26bb90f43936335508fab5ac271d4cf49065"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "04fe4301899409cc4c7ad20391c317c1f2bac534f4b2bff44a53e24e744e5324"
    sha256 cellar: :any,                 arm64_linux:       "d1d77c9fb197a7037c950a7894df8f389c7c85cfe1bdbd08c763ba22a41f67fe"
    sha256 cellar: :any,                 x86_64_linux:      "53e4a76687fad23b7d6101ec098494f2b277522c13a851478fffedbedbeffdb7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "hidapi"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Update to use system hidapi for linux build, upstream pr, https://github.com/timrogers/litra-rs/pull/210
    if OS.linux?
      inreplace "Cargo.toml",
                /^(\s*hidapi\s*=\s*)"([^"]+)"\s*$/,
                '\1{ version = "\2", default-features = false, features = ["linux-shared-hidraw"] }'
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/litra --version")
    assert_match "No Logitech Litra devices found", shell_output("#{bin}/litra devices")
  end
end
