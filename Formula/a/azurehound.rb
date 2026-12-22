class Azurehound < Formula
  desc "Azure Data Exporter for BloodHound"
  homepage "https://github.com/SpecterOps/AzureHound"
  url "https://github.com/SpecterOps/AzureHound/archive/refs/tags/v3.1.6.tar.gz"
  sha256 "a0636f2d29d972c8c0558dfcbea3f0175d28cf58909a6c49c42e1be7ca8ee035"
  license "GPL-3.0-or-later"
  head "https://github.com/SpecterOps/AzureHound.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f5f9473979387b35c6b3ba308595196f4484237d626806a682a094896adbf553"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2da6c499765bc0d83eb4fcfd16d66071bc4681a7234f6b727e4714e4c3de3c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2da6c499765bc0d83eb4fcfd16d66071bc4681a7234f6b727e4714e4c3de3c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2da6c499765bc0d83eb4fcfd16d66071bc4681a7234f6b727e4714e4c3de3c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4144e04e44517a56c9f3aa0a7568acafd1836bbae4d9ad809d57133b5353a381"
    sha256 cellar: :any,                 x86_64_linux:      "df7d6aa0a464d14493afa0381a2dfc2b8525b0cf61ed8d1520fcbacfecf39041"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/SpecterOps/AzureHound/v2/constants.Version=#{version}")

    generate_completions_from_executable(bin/"azurehound", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/azurehound --version")

    assert_match "No configuration file", shell_output("#{bin}/azurehound list 2>&1", 1)
  end
end
