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
    manifest_sha256 "9170a77f73700e7afe6f6814d02f3956d864799a128369706241007d51b1339a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "71d492988f216b00cf6656ec5589ca8f5bf6631814550f4665a1abff445b2bb4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "71d492988f216b00cf6656ec5589ca8f5bf6631814550f4665a1abff445b2bb4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "71d492988f216b00cf6656ec5589ca8f5bf6631814550f4665a1abff445b2bb4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6aa9254b4f67827c719d35a00857845d3f85b0f0ef6ae71c4695795d5b6a1b4a"
    sha256 cellar: :any,                 x86_64_linux:      "83147d8911d9a1d3b073717743a664a495610a8b64535fd3d0a731ab875ccb55"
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
