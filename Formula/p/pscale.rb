class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.361.0.tar.gz"
  sha256 "0889594e8cbcbdd319b7832d36a68e3a7db0fc39149426171643f690ee131424"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "da3ac92ac512f4ef167c4c2b67bc090f0bb848db6ae7af5d625ea470b45741f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3d018301b52a9c93258587ec845adce10c635a709b6a3a3baa33915b4e586867"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a6845e39d866db3cef3294a1cce274e9624123e1675cce610a45bbd4681a460"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f546e98c3e1cb19a8d7b6420a5130c18cdde61ef6131abca6e2ea320a396ed3f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b7ad6ba18b17bedb193e7be5511a52e5a7ad7f9b6852b8c4ff0d0857a263c1c5"
    sha256 cellar: :any,                 x86_64_linux:      "95ad1062cd9c6e45f36ba5fef68f6aa3b9e14d89a8e70dd92616208b0589094a"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pscale"

    generate_completions_from_executable(bin/"pscale", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pscale version")

    assert_match "Error: not authenticated yet", shell_output("#{bin}/pscale org list 2>&1", 2)
  end
end
