class Tfsort < Formula
  desc "CLI to sort Terraform variables and outputs"
  homepage "https://github.com/AlexNabokikh/tfsort"
  url "https://github.com/AlexNabokikh/tfsort/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "5fd632978f4e13c7841fbef7f46bd8122daee8897aca8080bc36f73331ddbba4"
  license "Apache-2.0"
  head "https://github.com/AlexNabokikh/tfsort.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "5b41ed4379d105edcc52f63152d6997bbac3a3c434bb233848258efe1aa1439f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "05daa972aa2e079e84dce16c405d74e702b788d28bfd22e1ce2e4f74d9c2e4e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05daa972aa2e079e84dce16c405d74e702b788d28bfd22e1ce2e4f74d9c2e4e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "05daa972aa2e079e84dce16c405d74e702b788d28bfd22e1ce2e4f74d9c2e4e8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "919f3a4b4d0d7ba6040c925ec9557d55fa97245c8486fbf1a2ee50da7fdff234"
    sha256 cellar: :any,                 x86_64_linux:      "0f47e1f78b6915409b9327b8e38b3d15b0b97ca5bb60ba4dbf0f25ade6fb922c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"tfsort", shell_parameter_format: :cobra)

    # install testdata
    pkgshare.install "internal/hclsort/testdata"
  end

  test do
    cp_r pkgshare/"testdata/.", testpath

    assert_empty shell_output("#{bin}/tfsort invalid.tf 2>&1")

    system bin/"tfsort", "valid.tofu"
    assert_equal (testpath/"expected.tofu").read, (testpath/"valid.tofu").read
  end
end
