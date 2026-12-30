class Dblab < Formula
  desc "Database client every command-line junkie deserves"
  homepage "https://dblab.app/"
  url "https://github.com/danvergara/dblab/archive/refs/tags/v0.56.0.tar.gz"
  sha256 "cdc2c4afbc8cb4d93d0e4f56c78a70faf58833179cc1f8c9a2dc244f97585644"
  license "MIT"
  head "https://github.com/danvergara/dblab.git", branch: "main"

  bottle do
    manifest_sha256 "7e3f1b946f717f53861963fb1da4097a68956c651e7651309864f89103693c9a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f73d33946449b02585508189738b5f2afb0e957475aed12664876d61dfb4ef6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f73d33946449b02585508189738b5f2afb0e957475aed12664876d61dfb4ef6c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f73d33946449b02585508189738b5f2afb0e957475aed12664876d61dfb4ef6c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f9dcfe160dc04ed82edca7e8bf51e93f9b049c75c20ddd3ace912313a7f801c"
    sha256 cellar: :any,                 x86_64_linux:      "55047ce2f5ef5f9b07a64ce37026ef536b8464c10b73e113931c8628da97351c"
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
