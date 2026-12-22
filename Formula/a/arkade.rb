class Arkade < Formula
  desc "Open Source Kubernetes Marketplace"
  homepage "https://blog.alexellis.io/kubernetes-marketplace-two-year-update/"
  url "https://github.com/alexellis/arkade/archive/refs/tags/0.12.3.tar.gz"
  sha256 "9508475aa14ea78ed2d7159113e54d4d9318f4031a848d52c8633680548c11d2"
  license "MIT"
  head "https://github.com/alexellis/arkade.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9cb0b9aec642f4e4cb01677bdd57370ea686dc9aa974c7a2b7c7ec49ae1edab5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f592d52106a11621564c9705bbf547b1e7258a757a8456074916416d447c09b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f592d52106a11621564c9705bbf547b1e7258a757a8456074916416d447c09b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f592d52106a11621564c9705bbf547b1e7258a757a8456074916416d447c09b9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9e7be50d7eab2178807628f94bc0a560d8e06667141874556a533a947bdc5195"
    sha256 cellar: :any,                 x86_64_linux:      "2c09f9a31265aa0e1cbeeb93ff34873978191c9c4aa1c3fb7021530db49684db"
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
