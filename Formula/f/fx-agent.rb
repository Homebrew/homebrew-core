class FxAgent < Formula
  desc "Tiny, open, embeddable, native coding agent"
  homepage "https://fx.sh"
  url "https://github.com/vercel-labs/fx/archive/refs/tags/v0.0.19.tar.gz"
  sha256 "604fc6c61f5d5418243c1623f9ef2d67bc842e0c0b9d372a7954fabe98ef851c"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/fx.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c05856757500c052e6ce69b200315e3b9d87b7cc2a6f1caf57d119c6a7c4a237"
    sha256                               arm64_golden_gate: "a1348134231240b55608da8eb0f13ccd6ff9cb5a385b3fd8b4b713d0e76100e6"
    sha256                               arm64_tahoe:       "562de39ec17e1b5dd814824247ee8e2d6c9b9f1c9d014debb41eec91574ae6c9"
    sha256                               arm64_sequoia:     "e55f34e409722833e478b83bd814e5825f348291dd771a29be63b7fb5f44b7cb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9d0902b99dacf33a127a5360f6762d67e2f39666d79602c93bad998a2217824f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "de5d5c6d539d6e1da0d579a17d7f26a508a9e91fc44907e730294c3c7758d5bf"
  end

  depends_on "zig" => :build

  conflicts_with "fx", because: "both install an `fx` binary"

  deny_network_access!

  def install
    system "zig", "build", *std_zig_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fx --version")

    output = shell_output("#{bin}/fx ask hello 2>&1", 1)
    assert_match "fx needs access to Vercel AI Gateway", output
  end
end
