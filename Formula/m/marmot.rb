class Marmot < Formula
  desc "Open-source data catalog exposing metadata to AI agents"
  homepage "https://marmotdata.io"
  url "https://github.com/marmotdata/marmot/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "14f358cc2db7597bd1e83f17ea8dbe47642168ec1e2569819faabfa9fc2c660c"
  license "MIT"
  head "https://github.com/marmotdata/marmot.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0beb3782d36088ddf024530d5ba8a25903ead6c2038969ebb798999e66fafdd8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e8f6ec398f34469afc9bad281a735207935067815f7f830d75c1f0e1fe49e5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7e8f6ec398f34469afc9bad281a735207935067815f7f830d75c1f0e1fe49e5f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7e8f6ec398f34469afc9bad281a735207935067815f7f830d75c1f0e1fe49e5f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "458c4c0366017d5896bda374edfcbe73702b051544b503525f86477aa3c983ea"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "54d29d06a670abdb989a5c5848050d543ff57bc2864358aff47bafeadde48ccf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[-X github.com/marmotdata/marmot/internal/cmd.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/marmot version")
    assert_match "MARMOT_SERVER_ENCRYPTION_KEY", shell_output("#{bin}/marmot generate-encryption-key")
  end
end
