class Godns < Formula
  desc "Dynamic DNS client with multiple providers support"
  homepage "https://github.com/TimothyYe/godns"
  url "https://github.com/TimothyYe/godns/archive/refs/tags/v3.4.8.tar.gz"
  sha256 "a24bbc944d8f328b28ee83e6e61571eaae1150292f04fe4ccffb4be97fbec3d7"
  license "Apache-2.0"
  head "https://github.com/TimothyYe/godns.git", branch: "master"

  bottle do
    manifest_sha256 "a6b496321fddbb1aad011907602ed408137716148bdf5d86a5020d120b486314"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7d1d4ec4850feb1d9a05527f552347b0c91d6aa3eb92109717a5b806acfcffcc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d1d4ec4850feb1d9a05527f552347b0c91d6aa3eb92109717a5b806acfcffcc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7d1d4ec4850feb1d9a05527f552347b0c91d6aa3eb92109717a5b806acfcffcc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9145bcf55e28ebb68a49c595de061d46375795b98ad4bbc9bc883a6019c7b5dd"
    sha256 cellar: :any,                 x86_64_linux:      "86e8da21fe992c2549af8aaaf8b2c4142dfe053c9af0129d89282f037116f948"
  end

  depends_on "go" => :build

  resource "web" do
    url "https://github.com/TimothyYe/godns/releases/download/v3.4.8/godns-web-v3.4.8.zip"
    sha256 "5923a81f15ead1a8d305182570af5f84c4d1ae8eceac2714f861e90a82dc0549"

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
