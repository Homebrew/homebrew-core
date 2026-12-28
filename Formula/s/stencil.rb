class Stencil < Formula
  desc "Modern living-template engine for evolving repositories"
  homepage "https://stencil.rgst.io"
  url "https://git.rgst.io/rgst-io/stencil/archive/v3.1.0.tar.gz"
  sha256 "f28734a248160656d1b102b996035a827004ce77eb47b161862b577449978c0f"
  license "Apache-2.0"
  head "https://git.rgst.io/rgst-io/stencil.git", branch: "main"

  bottle do
    manifest_sha256 "5237231268b5565400db2cc5a375307b9b36552df80acf954989ea05da252993"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd1e73090f460282dd70d97d841aff58d7743978170f83d56aecde9272107b5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d7f1ee890e7078af9404d7fe4f4279ef38d67b1496afe2aa709815a4b0d5029f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a9df76569c7714a94e3758a8ad459ea02bc53458c7f7c70219165597ba54d9b2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b1f99b438df1ec2a70a1a05de5401992341b3f029f1a38bc7ccd4db88f03324b"
    sha256 cellar: :any,                 x86_64_linux:      "d0e95bff684fa0c02f1246a50927bebe146e965d23c521264bf16ea31a2cc77e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X go.rgst.io/stencil/v3/internal/version.version=#{version}
      -X go.rgst.io/stencil/v3/internal/version.builtBy=#{tap.user}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/stencil"
    generate_completions_from_executable(bin/"stencil", "completion",
                                          shell_parameter_format: "",
                                          shells:                 [:bash, :zsh, :fish, :pwsh])
  end

  test do
    (testpath/"service.yaml").write "name: test"
    system bin/"stencil"
    assert_path_exists testpath/"stencil.lock"
  end
end
