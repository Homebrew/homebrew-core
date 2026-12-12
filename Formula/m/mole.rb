class Mole < Formula
  desc "Deep clean and optimize your Mac"
  homepage "https://mole.fit"
  url "https://github.com/tw93/Mole/archive/refs/tags/V1.77.0.tar.gz"
  sha256 "c930163dd266ba2f9d368ec287237d48eba7fb37b56102e72c2e7861bcdbcee5"
  license "GPL-3.0-or-later"
  head "https://github.com/tw93/Mole.git", branch: "main"

  # There exists a version like `vx.y.z-windows`
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "db49beef1fd66e41aa4c78f47ddb3063f5aa5c9b194324b426a76d5542b17780"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "283d58910587862ded62549cd9c0e5d1068d7cebbab8d06ee2be4531b61a948b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b5d731443604d961da76ed304d45cfe47f7d4da0999962e53f77f28b9f4e3748"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "01c7055bbd7d5bef24c73ba5d844aa8377dafbec3acc49ec8486f4909ae9e1f0"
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
