class Apko < Formula
  desc "Build OCI images from APK packages directly without Dockerfile"
  homepage "https://github.com/chainguard-dev/apko"
  url "https://github.com/chainguard-dev/apko/archive/refs/tags/v1.5.7.tar.gz"
  sha256 "18c356ec89c2a5d0e219303dc41357202cb66d7b93256195eb51497f3c97490b"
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
    manifest_sha256 "9186f01c8f6ecb2e9e671917b068db61b8a2f5d47d9dc8163bd762abaf64c732"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7665936d0065912d7a629a6517d090c3ea20e94975be0a53b463ff544443e75"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ef56e4a792a51e07855bd7677e1af66a2499f383500a2f26c5e3fbec022a634"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dd96d8ec4775acb1f36fc3998c7623228f2e08d056801de25364e694ab42bed9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b7b871a4228e3caf39d083d339b91d31ef487ba2ea46055148e832224bacab39"
    sha256 cellar: :any,                 x86_64_linux:      "db5b7920d48f30da0bc7c740b25a05ec5a0411a9a31fc1bf27f3877b39e3825f"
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
