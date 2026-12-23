class Mole < Formula
  desc "Deep clean and optimize your Mac"
  homepage "https://mole.fit"
  url "https://github.com/tw93/Mole/archive/refs/tags/V1.78.0.tar.gz"
  sha256 "8dbf6321e74842f24182c0e9d161e84a2790640a0a7e27caa0860b30c9c50351"
  license "GPL-3.0-or-later"
  head "https://github.com/tw93/Mole.git", branch: "main"

  # There exists a version like `vx.y.z-windows`
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "f96fec2b8cfbe872a925550d9983e3a9c58a1e57e86d7d3300511e47dce116d7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9339d1e395bd5334516ca2be54685f55872e84196f33acd8a88183593fa1aa51"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3267f8590ac245f86122fef87eb05eeb8f9124c3e507c53e10cf0cf5461640a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e2ab1d158ce1851ada7fe825321f074b7a541cffd2e41fd683a8fe61202daeda"
  end

  depends_on "go" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Remove prebuilt binaries
    buildpath.glob("bin/*-go").map(&:unlink)

    ldflags = "-X main.Version=#{version} -X main.BuildTime=#{time.iso8601}"
    %w[analyze status].each do |cmd|
      system "go", "build", *std_go_args(ldflags:, output: buildpath/"bin/#{cmd}-go"), "./cmd/#{cmd}"
    end

    libexec.install "mole", "bin", "lib"
    bin.install_symlink libexec/"mole"
    bin.install_symlink bin/"mole" => "mo"

    generate_completions_from_executable(bin/"mole", "completion")
  end

  test do
    # Point simctl at the CLT so the sandboxed Xcode simulator probes are skipped
    ENV["DEVELOPER_DIR"] = "/Library/Developer/CommandLineTools"
    assert_match version.to_s, shell_output("#{bin}/mole --version")
    output = shell_output("#{bin}/mole clean --dry-run 2>&1")
    assert_match "Dry run complete - no changes made", output
  end
end
