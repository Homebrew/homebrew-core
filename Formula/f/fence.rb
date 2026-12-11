class Fence < Formula
  desc "Lightweight sandbox for commands with network and filesystem restrictions"
  homepage "https://github.com/fencesandbox/fence"
  url "https://github.com/fencesandbox/fence/archive/refs/tags/v0.1.69.tar.gz"
  sha256 "d7f0e7f3482168c73ed89755e038946c33de82ccab19dd556d1ae3d8a1b754ba"
  license "Apache-2.0"
  head "https://github.com/fencesandbox/fence.git", branch: "main"

  bottle do
    manifest_sha256 "4bec3deadd8331d09f45d223ddb9e5916dd8cdb2fef489a60fd78f69d648c723"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "59eef04215c418b5cf80188d98bad8050db8d5db574f4442cf95fe846970222d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "59eef04215c418b5cf80188d98bad8050db8d5db574f4442cf95fe846970222d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59eef04215c418b5cf80188d98bad8050db8d5db574f4442cf95fe846970222d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "77c6f2474519dbee9d0b8d2ca3e684b3d8c0cdfc49cf71acb300668e45eb29cd"
    sha256 cellar: :any,                 x86_64_linux:      "dec03e6cab3c58b1c24afc7f4a05c731e402e6b6778e9efb55f1c279c0ecd803"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "bubblewrap" => :no_linkage
    depends_on "socat" => :no_linkage
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.buildTime=#{time.iso8601}
      -X main.gitCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/fence"

    generate_completions_from_executable(bin/"fence", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fence --version")

    # General functionality cannot be tested in CI due to sandboxing,
    # but we can test that config import works.
    (testpath/".claude/settings.json").write <<~JSON
      {}
    JSON
    system bin/"fence", "import", "--claude", "-o", testpath/".fence.json"
    assert_path_exists testpath/".fence.json"
  end
end
