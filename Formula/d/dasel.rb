class Dasel < Formula
  desc "JSON, YAML, TOML, XML, and CSV query and modification tool"
  homepage "https://daseldocs.tomwright.me"
  url "https://github.com/TomWright/dasel/archive/refs/tags/v3.12.1.tar.gz"
  sha256 "3f0357137f49afa6239a153082491042f8b196023b6c726bd496f7f45ce62402"
  license "MIT"
  head "https://github.com/TomWright/dasel.git", branch: "master"

  bottle do
    manifest_sha256 "9579ca1b8488d0481b8d5a188d6c1a248880b5b01c043d265f40ca47b79710a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "36d38d28c6b8877c02aa405a9012896708cb60f54a3f9cba998d34b76a39dcb3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "36d38d28c6b8877c02aa405a9012896708cb60f54a3f9cba998d34b76a39dcb3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "36d38d28c6b8877c02aa405a9012896708cb60f54a3f9cba998d34b76a39dcb3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f74b902d846714cb496e42976e4c00834be2f0b4994c77ca262ec07f6ed679e9"
    sha256 cellar: :any,                 x86_64_linux:      "6fafd359ac8a1410c9c33d55bbc156c4b07a7220df3e15e2a0be5471f8e9a728"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/tomwright/dasel/v#{version.major}/internal.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/dasel"

    generate_completions_from_executable(bin/"dasel", "completion", shells: [:bash, :zsh, :fish, :pwsh])

    (man1/"dasel.1").write Utils.safe_popen_read(bin/"dasel", "man")
  end

  test do
    assert_equal "\"Tom\"", pipe_output("#{bin}/dasel -i json 'name'", '{"name": "Tom"}', 0).chomp
    assert_match version.to_s, shell_output("#{bin}/dasel version")
  end
end
