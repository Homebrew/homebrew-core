class Rmpc < Formula
  desc "Terminal based Media Player Client with album art support"
  homepage "https://mierak.github.io/rmpc/"
  url "https://github.com/mierak/rmpc/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "6e77b98b3e0f95b88d4eb51b3e952cd5f4497bf2dbdd4ea4c615aca7d3fc969c"
  license "BSD-3-Clause"
  head "https://github.com/mierak/rmpc.git", branch: "master"

  bottle do
    manifest_sha256 "3cff5f450a27e8c59cbe3c2ac92c25674cd02186ba491c96010725279a60c188"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4bb4b36f9ec23bc2a9b0c240dc713af9808d37aef9d611582085674001da9071"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f587c8070b6dd702d01eacaa606c5e3e7c03c3b989a9ef23a644f545aef0e117"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c28a2db8e82134c7fda3a9eef3b3d5456d56013fb81259f6aa7e07ca618f1bc2"
    sha256 cellar: :any,                 arm64_linux:       "a3597d8804e0036be75999b965418f0c673c033599c2cb06f37c7e98ff54c096"
    sha256 cellar: :any,                 x86_64_linux:      "57b78c3ceff0805eafbf0f8230a8a9cf78f78350f933e4e485633e0c3c51ac14"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "rmpc")
  end

  test do
    assert_match(/#!\[enable/, shell_output("#{bin}/rmpc config"))
  end
end
