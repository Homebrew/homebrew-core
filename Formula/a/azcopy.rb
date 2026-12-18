class Azcopy < Formula
  desc "Azure Storage data transfer utility"
  homepage "https://github.com/Azure/azure-storage-azcopy"
  url "https://github.com/Azure/azure-storage-azcopy/archive/refs/tags/v10.34.4.tar.gz"
  sha256 "cc221974d3ab378dd1a62e690928e581dff61d630bd9a5fd4c80f8a91b378de4"
  license "MIT"
  head "https://github.com/Azure/azure-storage-azcopy.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3aad3a1f885512cc50eb727bb73f739e70690225133eecf111829b31baa80723"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0489faa8d79eb3200eecdf0de164cd8587315ab0d0e051f8c617fde58777d900"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cdf3b0af8d55ef263ec1b7ee8c165526f90a829efd01647cdc9c4f071e131719"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e73e633d8468c14fe7d23711aca0a9e6ab8c3c088e3dc128c1303f8a9c8c025d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cba477c861279610ea7e265418488d38010916c753e5148908d557272f4f15c0"
    sha256 cellar: :any,                 x86_64_linux:      "54178f1a7560366a34eb3e944125454e552319821849a5237204dac93e858680"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"azcopy", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Existing Jobs", shell_output("#{bin}/azcopy jobs list")
    assert_match version.to_s, shell_output("#{bin}/azcopy --version")
  end
end
