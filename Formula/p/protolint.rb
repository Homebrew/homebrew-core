class Protolint < Formula
  desc "Pluggable linter and fixer to enforce Protocol Buffer style and conventions"
  homepage "https://github.com/yoheimuta/protolint"
  url "https://github.com/yoheimuta/protolint/archive/refs/tags/v0.60.0.tar.gz"
  sha256 "2bac32cf2569b4f411f0525d5acf3d7c2b629aab81850ca28a297c9337fca59a"
  license "MIT"
  head "https://github.com/yoheimuta/protolint.git", branch: "master"

  bottle do
    manifest_sha256 "8f009b98d8ed4b5f038e88d14423ee497be2ee65390e036dad19280fe5b96e95"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "57c835a13dd9ba35bd56ae0b09b2ad6fe43e4038a16e60f553c0d16954d9f575"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "57c835a13dd9ba35bd56ae0b09b2ad6fe43e4038a16e60f553c0d16954d9f575"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57c835a13dd9ba35bd56ae0b09b2ad6fe43e4038a16e60f553c0d16954d9f575"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9172e097364589d7817de10632719c77d3de0cdf006818aed46e6c025309cbb7"
    sha256 cellar: :any,                 x86_64_linux:      "5176f8e4f6b5b2eb04d9ae39c1b41c4977f7030cc967e02e7ad4064e12521b07"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    protolint_ldflags = %W[
      -X github.com/yoheimuta/protolint/internal/cmd.version=#{version}
      -X github.com/yoheimuta/protolint/internal/cmd.revision=#{tap.user}
    ]
    protocgenprotolint_ldflags = %W[
      -X github.com/yoheimuta/protolint/internal/cmd/protocgenprotolint.version=#{version}
      -X github.com/yoheimuta/protolint/internal/cmd/protocgenprotolint.revision=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags: protolint_ldflags), "./cmd/protolint"
    system "go", "build",
      *std_go_args(ldflags: protocgenprotolint_ldflags, output: bin/"protoc-gen-protolint"),
      "./cmd/protoc-gen-protolint"

    pkgshare.install Dir["_example/proto/*.proto"]
  end

  test do
    cp_r Dir[pkgshare/"*.proto"], testpath

    output = "[invalidFileName.proto:1:1] File name \"invalidFileName.proto\" " \
             "should be lower_snake_case.proto like \"invalid_file_name.proto\"."
    assert_equal output,
      shell_output("#{bin}/protolint lint #{testpath}/invalidFileName.proto 2>&1", 1).chomp

    output = "Quoted string should be \"other.proto\" but was 'other.proto'."
    assert_match output, shell_output("#{bin}/protolint lint #{testpath}/simple.proto 2>&1", 1)

    assert_match version.to_s, shell_output("#{bin}/protolint version")
    assert_match version.to_s, shell_output("#{bin}/protoc-gen-protolint version")
  end
end
