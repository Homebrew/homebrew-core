class FxAgent < Formula
  desc "Tiny, open, embeddable, native coding agent"
  homepage "https://fx.sh"
  url "https://github.com/vercel-labs/fx/archive/refs/tags/v0.0.20.tar.gz"
  sha256 "279f8aa153abd6e7b9f9376d280485594d8859b94fc3e30768cfd9b45b010a18"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/fx.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1ec20b374d26ced05e43bbf34805e2677594113135b9b27efa572a09b65fe0d6"
    sha256                               arm64_golden_gate: "c0e945dc4d7b0806905ba9715c835c21cd06ec5fa6537fc9df74e46b7afc594e"
    sha256                               arm64_tahoe:       "f3bdc79c61fcd482085a9db484aa342d6574d20c45f7833de8ec18ff07ae5e21"
    sha256                               arm64_sequoia:     "97951dd3b8803aa24f42e49cb44a4f26014f0ef1592aa95e1fb87651afe34235"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "89ec4a5543386806e1885b4cc185945c5f915a5d5a11c31c43bbcced663242d3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5fd6503c7916ca729752ac81e223e53578212908ce5faec2f7bf8d876fbf4a99"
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
