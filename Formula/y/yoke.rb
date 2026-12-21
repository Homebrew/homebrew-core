class Yoke < Formula
  desc "Helm-inspired infrastructure-as-code package deployer"
  homepage "https://yokecd.github.io/docs/"
  # We use a git checkout since the build relies on tags for the version
  url "https://github.com/yokecd/yoke.git",
      tag:      "v0.24.0",
      revision: "3b5349d86c5af40ca8b23f697485914f53e8db7f"
  license "MIT"
  head "https://github.com/yokecd/yoke.git", branch: "main"

  bottle do
    manifest_sha256 "ab26202d2003bf176dde1daf871cc9259a49635441220f47c12bd62bdf903cba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f7d116bb5dd26dd32689f0887a479e316d02bad6f17e5b741e893a97e95153a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b15abf842a695787e7e9f26fc6aa07e7fe7caa34f13ce3eda0ee66cc942653e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0a46b3625946e7d507ad5ee84c2b77d8548e02e572793c84c57f2119021c8e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ab53ee0c8afade79e3bb70fd5f4039fcbb053c0916e384ff6dbbdc5abe4827e7"
    sha256 cellar: :any,                 x86_64_linux:      "4b6b898aa8763fbcd43e5b5f02d6bc3fa3c4aa3cffd2c9c8c5c7a4f776c6f4a9"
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
