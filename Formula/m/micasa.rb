class Micasa < Formula
  desc "TUI for tracking home projects, maintenance schedules, appliances and quotes"
  homepage "https://micasa.dev"
  url "https://github.com/micasa-dev/micasa/archive/refs/tags/v2.8.2.tar.gz"
  sha256 "147295292b73c6e94d1b4e139e54bf9b7f8dbee18932528c4f3959e6389a6cf4"
  license "Apache-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "8af3299643329fce6d4a5c06a563362a4fd941c911e86b3cad8e4dc624228826"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "12945fa60809cd429d5af3ae44226feaaa900e4158882696c708fde7f5bb27a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12945fa60809cd429d5af3ae44226feaaa900e4158882696c708fde7f5bb27a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "12945fa60809cd429d5af3ae44226feaaa900e4158882696c708fde7f5bb27a0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cfaa9b4b653f2a79e1c4f6ef41afc4199f9b8e952ffc338b7b823c7087123832"
    sha256 cellar: :any,                 x86_64_linux:      "6a0de6b4580653427a77659494d190795a32de1b5635e7b0f8daf5d0b5b8a35d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/micasa"
    generate_completions_from_executable(bin/"micasa", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/micasa --version")

    system bin/"micasa", "demo", "--seed-only", testpath/"demo.db"
    assert_path_exists testpath/"demo.db"
  end
end
