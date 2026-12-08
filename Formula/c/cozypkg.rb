class Cozypkg < Formula
  desc "CLI for managing Cozystack packages"
  homepage "https://cozystack.io"
  url "https://github.com/cozystack/cozystack/archive/refs/tags/v1.7.5.tar.gz"
  sha256 "f701ba9dd9ae3fa576315cc994ab74dc48edeb85a13915dd84fe2f522b0983ca"
  license "Apache-2.0"
  head "https://github.com/cozystack/cozystack.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "aa296af2dacc4ab96bdbc556e7107e416dc29292e822296673cff0096725b255"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60eefad4d8e9208e12bbcf132ec930b5d2d07d55b2c76541447a6debc9a83b9f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "da967369dd34c9e450b6366ab8376120706c176abfeb0a21b0df967f1e0d9faf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cf8591da5fa577d642b1724d39d8ab47b8d3627a4b9bb2c9b704128199761229"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e7558de8eac914d4f6c0a41cacb138e516897430133c7dbed5007f9c6e128a30"
    sha256 cellar: :any,                 x86_64_linux:      "b9ab9694c4821c1091b80a473f8d14a7cdfd362afe278696d79ddb62756707ff"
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
