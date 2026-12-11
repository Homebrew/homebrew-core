class Clarinet < Formula
  desc "Command-line tool and runtime for the Clarity smart contract language"
  homepage "https://stackslabs.com/"
  url "https://github.com/stx-labs/clarinet/archive/refs/tags/v4.3.0.tar.gz"
  sha256 "a1453d79a2fdc5ce6b9291e2c6931e4c330b0b8a6746d649d53dff48bb208a18"
  license "GPL-3.0-only"
  version_scheme 1
  head "https://github.com/stx-labs/clarinet.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1738c5c480c54d964b818b7602311f9411d0947596524a302f64cc7561af7731"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "63850aebf747c63d3295c6b36a444af7abee4dbff0764936bcf243feadaf1d7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fcfaafcdefd0a9b5eebb5d13ca6e0c6fe30f193aa9b236e29f022346015e7c14"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b24b901f1b68d97b7b9dd72a88a768f7a5d849e6aa048d158e3925d316c4e0c7"
    sha256 cellar: :any,                 arm64_linux:       "570dff2732f3d90aa953b0c21118e404e7e354e31ae248cc390d89bf86c037d5"
    sha256 cellar: :any,                 x86_64_linux:      "e8f21e6a08e516194a3ad376d207e38da73f42aa2d596eb7d59289f0404bbafe"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "components/clarinet-cli")
  end

  test do
    pipe_output("#{bin}/clarinet new test-project", "n\n")
    assert_match "name = \"test-project\"", (testpath/"test-project/Clarinet.toml").read
    system bin/"clarinet", "check", "--manifest-path", "test-project/Clarinet.toml"
  end
end
