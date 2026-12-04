class Cozypkg < Formula
  desc "CLI for managing Cozystack packages"
  homepage "https://cozystack.io"
  url "https://github.com/cozystack/cozystack/archive/refs/tags/v1.7.4.tar.gz"
  sha256 "ac7a91952534a53c7ffc1c09ac9c69ccadcb5482612667d2786b80f114343c3b"
  license "Apache-2.0"
  head "https://github.com/cozystack/cozystack.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "99926fc449fb3b86517ea93d77a09d156256a4e8f7f7beb4bd5ade9211c6db0b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c25f2bffd9b1950b5d36cabd0cce1c4fab187619622ff50ee2038b719880a93a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53aa77a9d1e78db70597d9924849e02e94208ac06b72bece8502a4dcf8447106"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03cdfd80d74f5974913068023cd9d54999872390274eb304f3c2e5c41ffdea21"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "39a380960acb93a27543b45f021b28047e65e2417ae18c53547ef0d30b195e48"
    sha256 cellar: :any,                 x86_64_linux:      "b968036dde6af60b81b4d63df4fec1d21b1fbf5c073a66bc01c1748b2458fdc7"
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
