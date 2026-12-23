class Cx < Formula
  desc "CLI for querying and managing Coralogix observability data"
  homepage "https://github.com/coralogix/cx-cli"
  url "https://github.com/coralogix/cx-cli/archive/refs/tags/v0.1.41.tar.gz"
  sha256 "aa6def5694fe54df45b6cd8e921e18529ac906910c6477c2960468dc8f3595cf"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "84857591a1e17e709eb6b06885b364a4982139949ac3a1be7f6bb136b090c4ab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b79d8c47d419dbe429bf0972b51a9e5a471f65944b3e904f7080922d3ec65e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "740130d6c8a8a40bc7c5041bcdaddb3aeaa5567691bf4646ebba3832768e755a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "138a703795df1d1df6fcf6fdeaff41816f7c690c631ac5a279f4eef4b563353b"
    sha256 cellar: :any,                 arm64_linux:       "bb5464e31a63b747f1f098f67f151aa94a6c437aeb37b1de62aeaae770ccf099"
    sha256 cellar: :any,                 x86_64_linux:      "1f7418124df9ee450149200a92cd3a65ae7fd78325843cbfe0d91924e1edb8fb"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["CX_NO_UPDATE_NOTIFIER"] = "1"
    assert_match version.to_s, shell_output("#{bin}/cx --version")

    schema = JSON.parse(shell_output("#{bin}/cx schema"))
    assert_equal "cx", schema["name"]
  end
end
