class Coder < Formula
  desc "Tool for provisioning self-hosted development environments with Terraform"
  homepage "https://coder.com"
  url "https://github.com/coder/coder/archive/refs/tags/v2.39.7.tar.gz"
  sha256 "102911881c5fbbc2cef101e6f00feb37df4daf69e97d6bc0491922a24ae5e120"
  license "AGPL-3.0-only"
  head "https://github.com/coder/coder.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e444c6b59e93cffc2beb236eb0d59cd28dc017b5073faad27617d843a20918a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0c83a7379416643f42af35ddd9322c1b9a1ad1efd0f3d72357e1854ab0f2ef9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32b60ae821c5219aae6495a65dd8cc3222541929625b2e229b42c247e06184eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8405bb0bc1f1d9db1d073860154c5b6fbc224c2850eb8c54d3ec7cad65cf6f3f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0e1f7bb0b9c3bcbb8f634c638f4e0fb49beeda8d9e79dc0acb4c3de77e245a66"
    sha256 cellar: :any,                 x86_64_linux:      "d336cc5802b4e3d7cf89bc9bbe9a0f931bcee356744e94c209e2dab78ee92cef"
  end

  # TODO: unpin go@1.26 when coder supports go 1.27
  depends_on "go@1.26" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/coder/coder/v2/buildinfo.tag=#{version}
      -X github.com/coder/coder/v2/buildinfo.agpl=true
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "slim"), "./cmd/coder"
  end

  test do
    version_output = shell_output("#{bin}/coder version")
    assert_match version.to_s, version_output
    assert_match "AGPL", version_output
    assert_match "Slim build", version_output

    assert_match "You are not logged in", shell_output("#{bin}/coder netcheck 2>&1", 1)
  end
end
