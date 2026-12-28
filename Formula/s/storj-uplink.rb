class StorjUplink < Formula
  desc "Uplink CLI for the Storj network"
  homepage "https://storj.io"
  url "https://github.com/storj/storj/archive/refs/tags/v1.168.0.tar.gz"
  sha256 "be810b130f795317619923788664d55402c3ae6b9d3ec6e7f249b983b41a6f25"
  license "AGPL-3.0-only"

  # Upstream creates stable releases and marks them as "pre-release" before
  # release (though some versions have permanently remained as "pre-release"),
  # so it's necessary to check releases. However, upstream has not marked
  # recent releases as "latest", so it's necessary to check all releases.
  # NOTE: We should return to using the `GithubLatest` strategy if/when
  # upstream reliably marks stable releases as "latest" again.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "bdd9313b929bed3d13f6e0ec42b8a3af179ceacfd831ee50ec6c8970ae0b721a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "177a6624e4010d9ce48a9ecd48d9f6a48b601da6098e59083c23100e28bc78cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "177a6624e4010d9ce48a9ecd48d9f6a48b601da6098e59083c23100e28bc78cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "177a6624e4010d9ce48a9ecd48d9f6a48b601da6098e59083c23100e28bc78cf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ef97b1f9cc43047436dd8f5126c89110adb58f47a08e020009a5aaf2a7e9ae64"
    sha256 cellar: :any,                 x86_64_linux:      "ea688eda49d6c844124489ce2008b5b150342650cf5e879d983e957bc22a7565"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"uplink"), "./cmd/uplink"
  end

  test do
    (testpath/"config.ini").write <<~INI
      [metrics]
      addr=
    INI
    ENV["UPLINK_CONFIG_DIR"] = testpath.to_s
    ENV["UPLINK_INTERACTIVE"] = "false"
    assert_match "No accesses configured", shell_output("#{bin}/uplink ls 2>&1", 1)
  end
end
