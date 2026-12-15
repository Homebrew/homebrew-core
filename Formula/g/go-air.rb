class GoAir < Formula
  desc "Live reload for Go apps"
  homepage "https://github.com/air-verse/air"
  url "https://github.com/air-verse/air/archive/refs/tags/v1.67.7.tar.gz"
  sha256 "855c5d1f05ad2bc6a46eea6727a64c1f915c403b446ee460e099b1323df78f31"
  license "GPL-3.0-or-later"
  head "https://github.com/air-verse/air.git", branch: "master"

  bottle do
    manifest_sha256 "3ac3aa677d06931f9d45d2b7d2191c6496ec51e5cefd3c1d24deb7d2cfe3d780"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd5adcbdb7f6975762b25aab246073a8f6172c1286de10a9e98a63c39eda52dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd5adcbdb7f6975762b25aab246073a8f6172c1286de10a9e98a63c39eda52dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd5adcbdb7f6975762b25aab246073a8f6172c1286de10a9e98a63c39eda52dc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "92a35a3ff30f9eb55f283b92a07218609d11980408b34433167e87058930403a"
    sha256 cellar: :any,                 x86_64_linux:      "30ed1749ef0e513fcf6e13c4e8a09cf695bca818b6ee52c8eb079ed5da4ab72f"
  end

  depends_on "go"

  conflicts_with "air", because: "both install binaries with the same name"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.BuildTimestamp=#{time.iso8601}
      -X main.airVersion=v#{version}
      -X main.goVersion=#{Formula["go"].version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"air")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/air -v 2>&1")
    (testpath/"air-test").mkpath
    cd testpath/"air-test" do
      system "go", "mod", "init", "air-test"
      system bin/"air", "init"
    end
    assert_path_exists testpath/"air-test/.air.toml"
  end
end
