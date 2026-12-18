class Arkade < Formula
  desc "Open Source Kubernetes Marketplace"
  homepage "https://blog.alexellis.io/kubernetes-marketplace-two-year-update/"
  url "https://github.com/alexellis/arkade/archive/refs/tags/0.12.2.tar.gz"
  sha256 "147e89047f07e9907dff1cb65a25ad4396d5a4278cd328bc0ab92e1c94cf46aa"
  license "MIT"
  head "https://github.com/alexellis/arkade.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "471b1fb2be8dbd58e725b8b2bdfed43c71ea9cf31af3113457c64d3d66e5d0a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d3ef731dded105e6e6ec607ca929190f02a11d48d07cf178d1ed85edbe28700"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d3ef731dded105e6e6ec607ca929190f02a11d48d07cf178d1ed85edbe28700"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d3ef731dded105e6e6ec607ca929190f02a11d48d07cf178d1ed85edbe28700"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7ffbf5a937683eb944517c394ddd6762febd839ed3d45eb18ef19ceedb1e755d"
    sha256 cellar: :any,                 x86_64_linux:      "fc5562edbea450e6c50f4795e50b04a200930c7c00af8201462d46459a5f4924"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/alexellis/arkade/pkg.Version=#{version}
      -X github.com/alexellis/arkade/pkg.GitCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)

    bin.install_symlink "arkade" => "ark"

    generate_completions_from_executable(bin/"arkade", shell_parameter_format: :cobra)
    # make zsh completion also work for `ark` symlink
    inreplace zsh_completion/"_arkade", "#compdef arkade", "#compdef arkade ark=arkade"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/arkade version")
    assert_match "Info for app: openfaas", shell_output("#{bin}/arkade info openfaas")
  end
end
