class Buf < Formula
  desc "New way of working with Protocol Buffers"
  homepage "https://buf.build"
  url "https://github.com/bufbuild/buf/archive/refs/tags/v1.76.0.tar.gz"
  sha256 "03f461d8e5a325bc67a86172994a8e9ec7de167a5aca0d256e4d72c314ee1f49"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/bufbuild/buf.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "24deba3ec3bcc973639bd4da8273159a932b8652c982270c0c6fc525918db547"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cbfa74c2aca9259bdf0026f28d1b9cbf8cfc3a042a0af109c2005e1a0aed392d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cbfa74c2aca9259bdf0026f28d1b9cbf8cfc3a042a0af109c2005e1a0aed392d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbfa74c2aca9259bdf0026f28d1b9cbf8cfc3a042a0af109c2005e1a0aed392d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e457db511b9e759015f774daee945cbc9f3cfb2a8446b375aa76564bec795be8"
    sha256 cellar: :any,                 x86_64_linux:      "66913f2f5cf361c91bf926760dbf18bd77d1767e010060140a34f742aac8f514"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    %w[buf protoc-gen-buf-breaking protoc-gen-buf-lint].each do |name|
      system "go", "build", *std_go_args(output: bin/name), "./cmd/#{name}"
    end

    generate_completions_from_executable(bin/"buf", shell_parameter_format: :cobra)
    man1.mkpath
    system bin/"buf", "manpages", man1
  end

  test do
    (testpath/"invalidFileName.proto").write <<~PROTO
      syntax = "proto3";
      package examplepb;
    PROTO

    (testpath/"buf.yaml").write <<~YAML
      version: v1
      name: buf.build/bufbuild/buf
      lint:
        use:
          - STANDARD
          - UNARY_RPC
      breaking:
        use:
          - FILE
        ignore_unstable_packages: true
    YAML

    expected = <<~EOS
      invalidFileName.proto:1:1:Filename "invalidFileName.proto" should be \
      lower_snake_case.proto, such as "invalid_file_name.proto".
      invalidFileName.proto:2:1:Files with package "examplepb" must be within \
      a directory "examplepb" relative to root but were in directory ".".
      invalidFileName.proto:2:1:Package name "examplepb" should be suffixed \
      with a correctly formed version, such as "examplepb.v1".
    EOS
    assert_equal expected, shell_output("#{bin}/buf lint invalidFileName.proto 2>&1", 100)

    assert_match version.to_s, shell_output("#{bin}/buf --version")
  end
end
