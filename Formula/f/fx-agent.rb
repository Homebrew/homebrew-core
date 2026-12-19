class FxAgent < Formula
  desc "Tiny, open, embeddable, native coding agent"
  homepage "https://fx.sh"
  url "https://github.com/vercel-labs/fx/archive/refs/tags/v0.0.21.tar.gz"
  sha256 "3baa242483d0d72d254450dd7f6ca2be00e7007d54fc5e6102c417763f714344"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/fx.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0b7158f12547d349b965e509d19af8d15f4a7e228189f2d8a570483607e5c016"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a35aa7574382ae159a49d9b0cf0fff7cfd3a5ef68964505636b5b724b825ad6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "42bf9a93b3a733f3240def19d9e58fedcac8d5ae6882682d86b97ad82be5f4c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18c303a9bb43e7a4c75da30399e55c32438434451069bca76d9d055114e7df94"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "151938fbf34b42c935422fe2e32c912cb57a3aedff19ef5004851b8085bce22d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cbc7d3dff66702cdb3720d5712a89571f7971c9f80dc94136d5989dd4a115e66"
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
