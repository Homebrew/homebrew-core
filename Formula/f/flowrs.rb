class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.10.tar.gz"
  sha256 "e7543e491b240941334bd4917fd10483f3d7a8f18b20dc563766f454f512c6b5"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "32b7cd9fa67f05e773ea0d732c6b194ddd47f8f70ebfc9b20fa38b4a9edd8a94"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3231bb4ad3c306df76af87e5116ad82ecbe630833039f4c25c016afa824fda9b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3437ef5836225cff6c88d4ed0296492f5eafe7b582cd67631ec575b35c11248"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c278f0eb452df384229a9a39c494eaec88d5a69e2edfd0b0d889486bf793fa82"
    sha256 cellar: :any,                 arm64_linux:       "fe6350ba977619ca27ac6896445bcb97be729ef46b643e283d54ed3a91478237"
    sha256 cellar: :any,                 x86_64_linux:      "451cd9a11f01de988c87318cb10f9e62961b873dc1dbf850f77b6515aaae404b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flowrs --version")
    assert_match "No servers found in the config file", shell_output("#{bin}/flowrs config list")
  end
end
