class Godns < Formula
  desc "Dynamic DNS client with multiple providers support"
  homepage "https://github.com/TimothyYe/godns"
  url "https://github.com/TimothyYe/godns/archive/refs/tags/v3.4.7.tar.gz"
  sha256 "8eee3dab5c894ac42aaf3797508c889f7d2f431778a58ceeb7b13cf41eafc1f3"
  license "Apache-2.0"
  head "https://github.com/TimothyYe/godns.git", branch: "master"

  bottle do
    manifest_sha256 "835f134657d40b66fb798b5597d22033fa7d1b15bbac561c56dbd77eb4f33f30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7d1d4ec4850feb1d9a05527f552347b0c91d6aa3eb92109717a5b806acfcffcc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d1d4ec4850feb1d9a05527f552347b0c91d6aa3eb92109717a5b806acfcffcc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7d1d4ec4850feb1d9a05527f552347b0c91d6aa3eb92109717a5b806acfcffcc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9145bcf55e28ebb68a49c595de061d46375795b98ad4bbc9bc883a6019c7b5dd"
    sha256 cellar: :any,                 x86_64_linux:      "86e8da21fe992c2549af8aaaf8b2c4142dfe053c9af0129d89282f037116f948"
  end

  depends_on "go" => :build

  resource "web" do
    url "https://github.com/TimothyYe/godns/releases/download/v3.4.7/godns-web-v3.4.7.zip"
    sha256 "6f8363b33c8e41290262a592b57b0bc1505e4aee26fd579b70436d5cf5889390"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    resource("web").stage(buildpath/"internal/server/out")
    system "go", "build", *std_go_args(ldflags: "-X main.Version=v#{version}"), "./cmd/godns"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/godns -h")

    (testpath/"config.json").write "{}"
    output = shell_output("#{bin}/godns -c #{testpath}/config.json 2>&1", 1)
    assert_match "Invalid settings", output
  end
end
