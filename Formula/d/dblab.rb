class Dblab < Formula
  desc "Database client every command-line junkie deserves"
  homepage "https://dblab.app/"
  url "https://github.com/danvergara/dblab/archive/refs/tags/v0.57.1.tar.gz"
  sha256 "6105f036ea629a3911e6162860c63bb868119544ba07e8f695d164b83d1738e6"
  license "MIT"
  head "https://github.com/danvergara/dblab.git", branch: "main"

  bottle do
    manifest_sha256 "3ccf839ed3fd0ea5a7c7a65d9eb89214ba31883e6656a4f87b53a6f3cfb1edd0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4589e6e284b41e30503f6068bd22962c5a5b15d94298be259dbe0579a160dbd9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4589e6e284b41e30503f6068bd22962c5a5b15d94298be259dbe0579a160dbd9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4589e6e284b41e30503f6068bd22962c5a5b15d94298be259dbe0579a160dbd9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c13c992cc6022139245cb05e11205425a178aa9bb464e7cad924e5e71970b9e9"
    sha256 cellar: :any,                 x86_64_linux:      "feae665ce38ceaaea81e895e8612504c2967b93f712768baa4b9a853f9ce7a60"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"dblab", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dblab --version")

    output = shell_output("#{bin}/dblab --url mysql://user:password@tcp\\(localhost:3306\\)/db 2>&1", 1)
    assert_match "connect: connection refused", output
  end
end
