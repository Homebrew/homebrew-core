class Melange < Formula
  desc "Build APKs from source code"
  homepage "https://github.com/chainguard-dev/melange"
  url "https://github.com/chainguard-dev/melange/archive/refs/tags/v0.66.4.tar.gz"
  sha256 "590109fb8a1011e090fb1ad8845ea84da4a8b27683543457b9c709fb796f52bb"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/melange.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7186137975df65689e2e9f90338ca5b348c0b2f3255f017254b99733dd5db35b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6c20814d5f2661b7f6eba2ff0a7be55eda56189b0bfa76990c0ba7ee0e8507d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6cadb52b6c186fd11e7017b2b0f013f7d82f2e1360629ac77a1f62a82207a422"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d88b89ffeb0d0bfe70b0d2c5056671ed1e26b1a0fdf7316708637123adb9f5f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9127def07eeb7def69c3acadf383e347b13bf4ec4356e4d4cb60726a602491a2"
    sha256 cellar: :any,                 x86_64_linux:      "34c3e296f0d24f1fde67e0f4ecd399565c33dd2bab3fa340d5043172bed0872c"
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
