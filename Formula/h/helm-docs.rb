class HelmDocs < Formula
  desc "Tool for automatically generating markdown documentation for helm charts"
  homepage "https://github.com/norwoodj/helm-docs"
  url "https://github.com/norwoodj/helm-docs/archive/refs/tags/v1.16.1.tar.gz"
  sha256 "3ef1bd34c699d5f4d3698255dc2449131fc197efabacf9a21124991e19b7df79"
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
    manifest_sha256 "2d2ea762ec3165e3c34ae34839909c3fbb21a3a1f82b3d221511580d2e624607"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30b72877289aeac45413a8c7404ebf2fc31c1f90e866054e04aea75303a5ef1e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30b72877289aeac45413a8c7404ebf2fc31c1f90e866054e04aea75303a5ef1e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30b72877289aeac45413a8c7404ebf2fc31c1f90e866054e04aea75303a5ef1e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eb690f70fad1ee2f606834fdc53fc994bcbb9e8b024a6749e04c6228d51c027d"
    sha256 cellar: :any,                 x86_64_linux:      "00d07fa55064b2969a02204eee32ae1c048a5f366cf24f149a66565704b99319"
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
