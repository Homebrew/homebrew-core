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
    manifest_sha256 "552dc6545994d8e2a729c8243b7325742ee9f361f365da4475dc293257e543ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "968c5aa175ef03eb7913071761ce5dcb074302ff047e574b0221ab42226aa121"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6c284e9d7bd04f50c68c7715e57c786984fada132bb159d916bc5c5087fe0266"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b379c5dcfbb0a22933bd6d2eaee0f82bc78e24573b19039ccf8fd9bfed5074cd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "84026be4c43eacd7beb66869f42526c510cb198ed236c46dee1d4813b8dce9cb"
    sha256 cellar: :any,                 x86_64_linux:      "cc5d8a1d0309478557ce9bcac66226952a53efe102f9e3567cb3cca02c70633b"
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
