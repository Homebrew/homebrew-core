class Mkbrr < Formula
  desc "Is a tool to create, modify and inspect torrent files. Fast"
  homepage "https://mkbrr.com/introduction"
  url "https://github.com/autobrr/mkbrr/archive/refs/tags/v1.30.0.tar.gz"
  sha256 "da0749fb88753bd65750f9ddbca6d3894c191b8fba7526833cf81b17f04c08f8"
  license "GPL-2.0-or-later"
  head "https://github.com/autobrr/mkbrr.git", branch: "develop"

  bottle do
    manifest_sha256 "a0989a482f337b3951942548466f2f3c25647709b63c8412b57d61e79917aab0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32670959e479006223a5f8f24afd2d0858238be229e502763373519d61c192c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32670959e479006223a5f8f24afd2d0858238be229e502763373519d61c192c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32670959e479006223a5f8f24afd2d0858238be229e502763373519d61c192c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2da0b5f7a248b79931a5d795397147d0fb10d61142363551c2037d0748e33aa9"
    sha256 cellar: :any,                 x86_64_linux:      "43eb560520bfa17146cc839b5f22ad649573a93225a8f417e2088137d85eab4d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mkbrr version")

    (testpath/"hello.txt").write "Hello, World!"
    system bin/"mkbrr", "create", (testpath/"hello.txt"), "-o", (testpath/"hello.torrent")

    assert_path_exists testpath/"hello.torrent", "Failed to create torrent file"
  end
end
