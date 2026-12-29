class DockerGen < Formula
  desc "Generate files from docker container metadata"
  homepage "https://github.com/nginx-proxy/docker-gen"
  url "https://github.com/nginx-proxy/docker-gen/archive/refs/tags/0.18.1.tar.gz"
  sha256 "f24c58167d7d7e706cfcc697f9d602243d9efea7a71bfae4e01b6b0d5c1100a2"
  license "MIT"
  head "https://github.com/nginx-proxy/docker-gen.git", branch: "main"

  bottle do
    manifest_sha256 "d7c0d5fbd5dc1d60a7c8d82c8b219e26dcd939ff631b065594a700e73f7ef07e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "356e06b61593665a7532b3f16733dbe52c9c3d6e9eb965e6329647485e493f58"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "356e06b61593665a7532b3f16733dbe52c9c3d6e9eb965e6329647485e493f58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "356e06b61593665a7532b3f16733dbe52c9c3d6e9eb965e6329647485e493f58"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3ce84a8f4b99d68cfa353e76d7dbb964c7316f7c17da09cc1996dc23cf3de579"
    sha256 cellar: :any,                 x86_64_linux:      "9a6aa2ee18d5c25842ca2e74a85574ccf43bfe4fadc56d535cc13390c659adf7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.buildVersion=#{version}"), "./cmd/docker-gen"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/docker-gen --version")
  end
end
