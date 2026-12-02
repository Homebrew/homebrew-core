class HelmDocs < Formula
  desc "Tool for automatically generating markdown documentation for helm charts"
  homepage "https://github.com/norwoodj/helm-docs"
  url "https://github.com/norwoodj/helm-docs/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "6d4c8ded5f0f51cbbbf0bc087731940204e1a0fae775730c35da33aca691f83c"
  license "GPL-3.0-or-later"
  head "https://github.com/norwoodj/helm-docs.git", branch: "master"

  # This repository originally used a date-based version format like `19.0110`
  # (from 2019-01-10) instead of the newer `v1.2.3` format. The regex below
  # avoids tags using the older version format, as they will be treated as
  # newer until version 20.x.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d{1,3})(?:\.\d)*)$/i)
  end

  bottle do
    manifest_sha256 "d45334c1de7b0179b761b9ad9bc97953b077cb7cdca22ae4acfa388f3df9aaf3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9ebefb117abbd7b5fa44212934f19afcfd39f778a46324be76e6e5f534bc6ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9ebefb117abbd7b5fa44212934f19afcfd39f778a46324be76e6e5f534bc6ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e9ebefb117abbd7b5fa44212934f19afcfd39f778a46324be76e6e5f534bc6ad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6a23245abdc299d5e2a877dd46ae656f00aca2b0fe2703ef41cda9c6553eb2c1"
    sha256 cellar: :any,                 x86_64_linux:      "1b96664ad8ab34187c9ab1dcb92a8d35be14bec855219faa4479e5965b6bf1ef"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/helm-docs"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/helm-docs --version")

    (testpath/"Chart.yaml").write <<~YAML
      apiVersion: v2
      name: test-app
      description: A test Helm chart
      version: 0.1.0
      type: application
    YAML

    (testpath/"values.yaml").write <<~YAML
      replicaCount: 1
      image: "nginx:1.19.10"
      service:
        type: ClusterIP
        port: 80
    YAML

    output = shell_output("#{bin}/helm-docs --chart-search-root . 2>&1")
    assert_match "Generating README Documentation for chart .", output
    assert_match "A test Helm chart", (testpath/"README.md").read
  end
end
