class OpenscaCli < Formula
  desc "OpenSCA is a supply-chain security tool for security researchers and developers"
  homepage "https://opensca.xmirror.cn"
  url "https://github.com/XmirrorSecurity/OpenSCA-cli/archive/refs/tags/v3.0.12.tar.gz"
  sha256 "79335bd9c09a6723a9914b5e5ac529a92846bf9ec504f62c54d1dda652a798a6"
  license "Apache-2.0"
  head "https://github.com/XmirrorSecurity/OpenSCA-cli.git", branch: "master"

  bottle do
    manifest_sha256 "6beca14170f6f6fe382f8fe5504e73b40be9c5cd7b5fbdcc73196adfbaf43340"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "08559246e0861dc9967e28a9e1e838260a76e57bc3c6d1d223e8e4cc6db74f87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6ac96376b4820408af7f71ae4814f241bdb6f012143e720e8fd8cee4e7b9a310"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dea043bfa9b8bb7a3609deab5633dfc45cf56da1478032881cb4df4c3fc2c2da"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a07cbf6f7e6a608302375ba5c4741522923ac5d2f5d70bdee050468846ff0716"
    sha256 cellar: :any,                 x86_64_linux:      "fcd1043c8cfd2914bca06cd1997df0b6cd709690703086290da207ff7ae20f1a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    system bin/"opensca-cli", "-path", testpath
    assert_path_exists testpath/"opensca.log"
    assert_match version.to_s, shell_output("#{bin}/opensca-cli -version")
  end
end
