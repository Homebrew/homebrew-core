class Pint < Formula
  desc "Prometheus rule linter/validator"
  homepage "https://cloudflare.github.io/pint/"
  url "https://github.com/cloudflare/pint/archive/refs/tags/v0.91.0.tar.gz"
  sha256 "50de4cdce4d1890bc9c5342220f428e2f3768fe5195060fc13a164e4f721d64b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "cb29bf16a82f33e320a1b7022159f17f212f2136526c663f8c40383424d8b387"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6793dfcab2116738138a252e64f12a7b313860e956f899cb2d93b0f34b483169"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4c39cb4c4e4c0876def7942f2029043500b39573d6357ca86b2a4c5901f3457"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b10877a7aaf56c388efeb738f20b1edc600161de0e333bd370b7641a0e9413ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "232d5d25f47095893fbdd90bd1badda08511efef1ec380540e38723f9acaa6f9"
    sha256 cellar: :any,                 x86_64_linux:      "903d31c4e039f8a8ae8f686bbc221bedca7959c394f1185ba886ea87b1461cf9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pint"

    pkgshare.install "docs/examples"
  end

  test do
    (testpath/"test.yaml").write <<~YAML
      groups:
      - name: example
        rules:
        - alert: HighRequestLatency
          expr: job:request_latency_seconds:mean5m{job="myjob"} > 0.5
          for: 10m
          labels:
            severity: page
          annotations:
            summary: High request latency
    YAML

    cp pkgshare/"examples/simple.hcl", testpath/".pint.hcl"

    output = shell_output("#{bin}/pint -n lint #{testpath}/test.yaml 2>&1")
    assert_match "level=INFO msg=\"Loading configuration file\" path=.pint.hcl", output
    assert_match "level=INFO msg=\"Problems found\" Warning=7", output

    assert_match version.to_s, shell_output("#{bin}/pint version")
  end
end
