class Coder < Formula
  desc "Tool for provisioning self-hosted development environments with Terraform"
  homepage "https://coder.com"
  url "https://github.com/coder/coder/archive/refs/tags/v2.39.5.tar.gz"
  sha256 "5c43b7aac49fe516af2db3dcb1c45582ac11653f987a24af2ef54d5dc78adaef"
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
    manifest_sha256 "2f691bcfe8291ecbc8296170b4ce654482f6abff152bc68457a6e5e6a0fd2c34"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4f890d4bd6de46e446692c2e1a7502ca52661fcc500cd2173cdc164d110593ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ee5e6919d8bcfd27c72994e015e656e79a7a0794f3261f93914f1ae436588d0d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e1f8f3b9a7ea29c70d7cc2946ad192506fd38bacf0b1e070af44be4bce2c6c83"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "83ae48c6f74b151919a271acbcd3d2f61f2ba1b8ec92472694cfb107e3e39fd9"
    sha256 cellar: :any,                 x86_64_linux:      "fecfd6580d9b4de6e8e30765ec71b0115d58bb71492b1866aeedf40029d31b85"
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
