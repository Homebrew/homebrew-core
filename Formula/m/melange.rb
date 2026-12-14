class Melange < Formula
  desc "Build APKs from source code"
  homepage "https://github.com/chainguard-dev/melange"
  url "https://github.com/chainguard-dev/melange/archive/refs/tags/v0.66.3.tar.gz"
  sha256 "d6a4a4ebe25fabe58ace817fd8040672ceb85ca057c262014a50b190e6a2120f"
  license "Apache-2.0"
  head "https://github.com/chainguard-dev/melange.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0dce379f145c4b0fc7be7e48cb358395b08f40c2cf2597eb7ec923d05aa0f689"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "376600c23361584af450a895620c09ea1e174457c7f6c4bdd5903663dd9f1b81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73f6ae1d079beeeba3693d6a760dde49b71e510c1f782e250a3660d424704620"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "352882447509ebb8f6347c54e8b2a297514058ad7406ed91c36d5f17ce406bd4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "11c4086f60e1812e04a99f62e590ea4eeebabd45b530eadec7638cc31fd2391c"
    sha256 cellar: :any,                 x86_64_linux:      "489e07014f1824daa4bfe0fc76267d0b6acf36d3f95e76b07015c49f7dbaa837"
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
