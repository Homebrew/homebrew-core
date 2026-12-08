class Yoke < Formula
  desc "Helm-inspired infrastructure-as-code package deployer"
  homepage "https://yokecd.github.io/docs/"
  # We use a git checkout since the build relies on tags for the version
  url "https://github.com/yokecd/yoke.git",
      tag:      "v0.23.3",
      revision: "60892cc6fb5dbea908e5ee51a32291a696444100"
  license "MIT"
  head "https://github.com/yokecd/yoke.git", branch: "main"

  bottle do
    manifest_sha256 "72ee798c0b55549d4299c7a19efaaa3a9245ce8fe119e6f4bf67a11ab748a3d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0b4b52b658aa851e53ad3cb17a256b8d5e8bce162788155d804f07b3d44bf086"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de8116a4bbf87e5954d2ae97c42011cc03e788021ac7e2af6b5a29c7fbcb6106"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a8e5c4b1624c7dcb8c27598437895d14a685c7bc49fdb580446f819b6bc7bced"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6937b74c7b4fa5bb489168d8102b4ee6e1812c2b79835876189da86267b80948"
    sha256 cellar: :any,                 x86_64_linux:      "89936b152cb1af7c8cdc2f3d21bdaa4721f86483dd8b2946cee425d4799289bc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/yoke"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yoke version")

    assert_match "failed to build k8 config", shell_output("#{bin}/yoke inspect 2>&1", 1)
  end
end
