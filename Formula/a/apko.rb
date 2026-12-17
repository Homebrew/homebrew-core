class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.19.tar.gz"
  sha256 "475ff44bef693a7e206f99f93fb1480e8d6f0b91cc548bc0b3bc708cfc316369"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/apko.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "404aa7998e1425d5bea8bcd6e567615e465d3dfc0b09a52b68e5c5498945fdd0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4c3b25bd6538de8448e7d9d257daf52247f3bd2f6761f62cdffdc36f56109d2f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "412c67ac0ebb453140443de6d896c9eab751665a33c3f04e8a63ee0f11d6784c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "663f7aa214ac8178e7fc2c011497478225a2f6b6cfe2a9b3ef1f59be4467365b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cdf2e5ad2b11c2e729d63a87452b0e33083bb8a713b562419add437e072dc23e"
    sha256 cellar: :any,                 x86_64_linux:      "5a17df36bdbb583a8168914b735eb72cd41a285cef084ac286e6e0e91a7d342c"
  end

  depends_on "go" => :build

  # `test do` block queries Alpine package repositories
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X sigs.k8s.io/release-utils/version.gitVersion=#{version}
      -X sigs.k8s.io/release-utils/version.gitCommit=#{tap.user}
      -X sigs.k8s.io/release-utils/version.gitTreeState=clean
      -X sigs.k8s.io/release-utils/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"apko", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test.yml").write <<~YAML
      contents:
        repositories:
          - https://dl-cdn.alpinelinux.org/alpine/edge/main
        packages:
          - apk-tools

      entrypoint:
        command: /bin/sh -l

      # optional environment configuration
      environment:
        PATH: /usr/sbin:/sbin:/usr/bin:/bin

      # only key found for arch riscv64 [edge],
      archs:
        - riscv64
    YAML
    system bin/"apko", "build", testpath/"test.yml", "apko-alpine:test", "apko-alpine.tar"
    assert_path_exists testpath/"apko-alpine.tar"

    assert_match version.to_s, shell_output("#{bin}/apko version")
  end
end
