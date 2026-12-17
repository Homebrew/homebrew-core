class Azcopy < Formula
  desc "Azure Storage data transfer utility"
  homepage "https://github.com/Azure/azure-storage-azcopy"
  url "https://github.com/Azure/azure-storage-azcopy/archive/refs/tags/v10.34.3.tar.gz"
  sha256 "b524e619102a789b8d575006a45601ffdf52f937026fde88aedd799539399025"
  license "MIT"
  head "https://github.com/Azure/azure-storage-azcopy.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dbccddc96bdfff1f1aa3a62d0a97ae01b5367799971a4c63d049857ba5a7145d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af489e6e9e7580683e32000e1962eb1f498ab6bbaaf05ded778e9983437bf90d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec0dbe76fa42bfff86b887a8dfadb311277effe2b4908a102b6acba88ff05d0b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4d50cea492c98f26b00ece8aa9230fcf665d0eff36e1dc7bf8ca630a7f01ce87"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "03be519f0cc33a2e4c5e30b658980b8d8587b4bc80791ea9903f71ab3a771d82"
    sha256 cellar: :any,                 x86_64_linux:      "34a4bb58e1cd903aaffbf6dc76504f772ea084168d3a9e9ec4b4068cee5cfeb9"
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
