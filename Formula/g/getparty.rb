class Getparty < Formula
  desc "Multi-part HTTP download manager"
  homepage "https://github.com/vbauerster/getparty"
  url "https://github.com/vbauerster/getparty/archive/refs/tags/v1.29.3.tar.gz"
  sha256 "7e210c639810d3fd983bbd7382374636940de37b8dd9473e239e2ae30b0e8001"
  license "BSD-3-Clause"
  head "https://github.com/vbauerster/getparty.git", branch: "master"

  bottle do
    manifest_sha256 "a37a1a91575faee0170488432062408c9a352f11a501aaadabff758c76fa5266"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e673d478a3666e8c0b0cab51cb52c082a63fe5a71ab13b319823b71ac86c3559"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e673d478a3666e8c0b0cab51cb52c082a63fe5a71ab13b319823b71ac86c3559"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e673d478a3666e8c0b0cab51cb52c082a63fe5a71ab13b319823b71ac86c3559"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e1f709ffdbbb731f918e14a70ad58aa6364d3551687f8b2b7fc6eb36f984d4c3"
    sha256 cellar: :any,                 x86_64_linux:      "6df460ddfe99eeb5b2507d08fa5bd9929f5c5a16001a8117bef7563b22df7638"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The commit variable only displays 7 characters, so we can't use #{tap.user} or "Homebrew".
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=brew
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/getparty"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/getparty --version")

    output = shell_output("#{bin}/getparty http://media.vimcasts.org/videos/10/ascii_art.ogv")
    assert_match "\"ascii_art.ogv\" saved", output
  end
end
