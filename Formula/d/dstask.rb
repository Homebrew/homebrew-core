class Dstask < Formula
  desc "Git-powered personal task tracker"
  homepage "https://github.com/naggie/dstask"
  url "https://github.com/naggie/dstask/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "71ae06f8f2e02ccbccd69f59f84c4036242e3d26ab14d001d68ce7f6a33881ba"
  license "MIT"
  head "https://github.com/naggie/dstask.git", branch: "master"

  bottle do
    manifest_sha256 "97fa0edc8c30fb14e81d35305811e0e10433e1e27a0eda27158100cd196a1c50"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "72ebfda7ae53958394f27525f42452d3bd8050cbc0c69aaf7dfd55c34ce037b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72ebfda7ae53958394f27525f42452d3bd8050cbc0c69aaf7dfd55c34ce037b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72ebfda7ae53958394f27525f42452d3bd8050cbc0c69aaf7dfd55c34ce037b9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "32f12d09a2321fbb5bf8e5ac05725e16255b6aa688eed3f1f5bf080db5d44244"
    sha256 cellar: :any,                 x86_64_linux:      "c32ece04a0d23c2367b57f0915e985b12b186f27bc65ba16edd1c32d829414c5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/naggie/dstask.GIT_COMMIT=#{tap.user}
      -X github.com/naggie/dstask.VERSION=#{version}
      -X github.com/naggie/dstask.BUILD_DATE=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/dstask"
    system "go", "build", *std_go_args(ldflags:, output: bin/"dstask-import"), "./cmd/dstask-import"

    bash_completion.install "completions/bash.sh" => "dstask"
    fish_completion.install "completions/completions.fish" => "dstask.fish"
    zsh_completion.install "completions/zsh.sh" => "_dstask"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dstask version")

    mkdir ".dstask" do
      system "git", "init"
      system "git", "config", "user.name", "BrewTestBot"
      system "git", "config", "user.email", "BrewTestBot@test.com"
    end

    system bin/"dstask", "add", "Brew the brew"
    system bin/"dstask", "start", "1"
    assert_match "Brew the brew", shell_output("#{bin}/dstask show-active")
    system bin/"dstask", "done", "1"
  end
end
