class Ipapatch < Formula
  desc "CLI tool to patch iOS IPA files and their plugins"
  homepage "https://github.com/asdfzxcvbn/ipapatch"
  url "https://github.com/asdfzxcvbn/ipapatch/archive/refs/tags/v2.1.5.tar.gz"
  sha256 "f7d84f1379ce4f56cf56518f09905853ab00d1b4bfe2eeadb444a060d799a77f"
  license "MIT"
  head "https://github.com/asdfzxcvbn/ipapatch.git", branch: "main"

  bottle do
    manifest_sha256 "8a9c8875a96e827fd09608771e40c2e9be4fe07ae7a7f24af88203ce2d25e195"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fa7452f28ec413a258d82f2c8be9ab9d7b637d81fa55a824a7f56a0c335734a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f9765b13b91c0f7431ed135be36ec31e0f8c80b2202111e2f8d5ddeaf475316d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "878cb64d1f4bb5563b15c47d6d6394c7c07780a4304e1a9af1b3039e196fc75b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cdb7177ece6ec9d3bc2361c0f484ea6866fada77093b6bbc6ab01b473a9b2223"
    sha256 cellar: :any,                 x86_64_linux:      "c0d912cb2924b4bf107ade1d6c96874042096089b2a06b8ef2a63c67e0e16f11"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"fake.ipa").write "not a real ipa"
    output = shell_output("#{bin}/ipapatch --input #{testpath}/fake.ipa --inplace --noconfirm 2>&1", 1)
    assert_match "not a valid zip file", output
  end
end
