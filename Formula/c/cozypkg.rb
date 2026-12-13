class Cozypkg < Formula
  desc "CLI for managing Cozystack packages"
  homepage "https://cozystack.io"
  url "https://github.com/cozystack/cozystack/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "a0ad82ccddb3d5c748b06e25b1267d755f04640c0412d813ee7b46b9aba826cd"
  license "Apache-2.0"
  head "https://github.com/cozystack/cozystack.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5778ba3fb6f8149591288ef51f53f91e20a5c61eef8f47a866e57e7cabf741f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c89b36b40551f76a132ac0dabc08b6a2bfdcdfd56fa32126de0ca032e4e05fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ab206d405f7d8f0e40367aa02a33219a78f7d28448cf5734a23cae5f4455aa46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b3a8ea89a48d85e17f0d3d8f2b89e420eae8a2ac210ffd61403725cefc7a86d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f1005449dbe8302d0e4ebff8cb210ede9d6a1c6da29e68cf60d02e3f934bd274"
    sha256 cellar: :any,                 x86_64_linux:      "ef662ec19592f261cb1910be2ceb028708cd596560be2eddf3dc8e9e786cd4ae"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/cozystack/cozystack/cmd/cozypkg/cmd.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/cozypkg"
    generate_completions_from_executable(bin/"cozypkg", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cozypkg --version")

    ENV["KUBECONFIG"] = testpath/"nonexistent-kubeconfig"
    output = shell_output("#{bin}/cozypkg list 2>&1", 1)
    assert_match "failed to get kubeconfig", output
    assert_match "try setting KUBERNETES_MASTER environment variable", output
  end
end
