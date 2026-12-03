class Melange < Formula
  desc "Build APKs from source code"
  homepage "https://github.com/chainguard-dev/melange"
  url "https://github.com/chainguard-dev/melange/archive/refs/tags/v0.66.1.tar.gz"
  sha256 "697f33eb723fa6fefad338d8bc5d2f8addf45cd42579715761293bc6e863cdeb"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/melange.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5fe5397ea157a5d76c69112d538db71076cb25f55515b3bd0975437820a99924"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be3a3df6a0b509ea9170189d781460a07d40c95d7f3ae9d0e63a024dc97ed9d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4aad8e67a6dd61f2d2c94cea86d7423b095f9ada22217508dd50e90b71cb4e94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "232708c53edc0feece74b471164923b2dbfce575df9dc6d5775c360c81004b5c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a62c4c698a3e5b17f2793e60749473557c42a433923e368edb6c9b405beebc06"
    sha256 cellar: :any,                 x86_64_linux:      "d5c47b95cce33430a0546e8f3e6a694e33c38634430e0525f87963cb4dad8638"
  end

  depends_on "go" => :build

  deny_network_access!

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

    generate_completions_from_executable(bin/"melange", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test.yml").write <<~YAML
      package:
        name: hello
        version: 2.12
        epoch: 0
        description: "the GNU hello world program"
        copyright:
          - paths:
            - "*"
            attestation: |
              Copyright 1992, 1995, 1996, 1997, 1998, 1999, 2000, 2001, 2002, 2005,
              2006, 2007, 2008, 2010, 2011, 2013, 2014, 2022 Free Software Foundation,
              Inc.
            license: GPL-3.0-or-later
        dependencies:
          runtime:

      environment:
        contents:
          repositories:
            - https://dl-cdn.alpinelinux.org/alpine/edge/main
          packages:
            - alpine-baselayout-data
            - busybox
            - build-base
            - scanelf
            - ssl_client
            - ca-certificates-bundle

      pipeline:
        - uses: fetch
          with:
            uri: https://ftp.gnu.org/gnu/hello/hello-${{package.version}}.tar.gz
            expected-sha256: cf04af86dc085268c5f4470fbae49b18afbc221b78096aab842d934a76bad0ab
        - uses: autoconf/configure
        - uses: autoconf/make
        - uses: autoconf/make-install
        - uses: strip
    YAML

    assert_equal "hello-2.12-r0", shell_output("#{bin}/melange package-version #{testpath}/test.yml")

    system bin/"melange", "keygen"
    assert_path_exists testpath/"melange.rsa"

    assert_match version.to_s, shell_output("#{bin}/melange version 2>&1")
  end
end
