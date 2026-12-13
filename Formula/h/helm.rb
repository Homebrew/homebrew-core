class Helm < Formula
  desc "Kubernetes package manager"
  homepage "https://helm.sh/"
  url "https://github.com/helm/helm.git",
      tag:      "v4.3.3",
      revision: "cd79a8946f4c14b5c153fe988f14d0b2fe32f11c"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/helm/helm.git", branch: "main"

  bottle do
    manifest_sha256 "cf98086815c19f47cc0e972dc8dfa5c390f668d6818678854b2e2c8689df1bd4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8910b12a8561cd90591764e3c12c99aee1f5ca8f6a3bfa5358335d2866bc712e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "57a17268264395ffb0ee01e9c99e0cb18c3d3009097eaab74b553aa061483669"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "630da9e82813b5464f3dd127ac2b9f5f56a316dcce0536447e86a2c58a9f701a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7fc9446c56153dcc22e0525c4a35bab70ad113676a6e7beb0d51d422b5af3dec"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ade928c17dffad3534ad38dd22b911024ce1f795e3496e4310ec2e40c400da5c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # `make build` runs `go mod tidy`, which needs the full module graph
    system "go", "mod", "download", "all"
  end

  def install
    system "make", "build"
    bin.install "bin/helm"

    mkdir "man1" do
      system bin/"helm", "docs", "--type", "man"
      man1.install Dir["*"]
    end

    generate_completions_from_executable(bin/"helm", shell_parameter_format: :cobra)
  end

  test do
    system bin/"helm", "create", "foo"
    assert File.directory? testpath/"foo/charts"

    version_output = shell_output("#{bin}/helm version 2>&1")
    assert_match "GitCommit:\"#{stable.specs[:revision]}\"", version_output
    assert_match "Version:\"v#{version}\"", version_output
  end
end
