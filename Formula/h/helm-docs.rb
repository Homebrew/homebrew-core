class HelmDocs < Formula
  desc "Tool for automatically generating markdown documentation for helm charts"
  homepage "https://github.com/norwoodj/helm-docs"
  url "https://github.com/norwoodj/helm-docs/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "d216f2d69e24a761864149e55772f6aecfee4038aa8fa155c42aac19d9ce2ad1"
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
    manifest_sha256 "035ce031a25c76eeaeda418f775aeb7d61ac683c0204dcec40491995011f61d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb22be4c9dd64cea0f6fb6b3103c8b6b737022aada35181e00b92af1162b4ba1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fb22be4c9dd64cea0f6fb6b3103c8b6b737022aada35181e00b92af1162b4ba1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb22be4c9dd64cea0f6fb6b3103c8b6b737022aada35181e00b92af1162b4ba1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e8abe84fd9862812218b3620bc77af78114710211f8e880913cf1489a25ad5af"
    sha256 cellar: :any,                 x86_64_linux:      "5024f84ce4a3d9f0965f1d560b6d9919c6c8a8bc0c230be129ce09228f51468c"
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
