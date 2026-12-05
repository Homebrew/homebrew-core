class Mole < Formula
  desc "Deep clean and optimize your Mac"
  homepage "https://mole.fit"
  url "https://github.com/tw93/Mole/archive/refs/tags/V1.76.0.tar.gz"
  sha256 "a16274ee1bdcc2f62150fd40a41c5bde32780c9070231ed57348b48fb2039301"
  license "GPL-3.0-or-later"
  head "https://github.com/tw93/Mole.git", branch: "main"

  # There exists a version like `vx.y.z-windows`
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "99f45d59f960535ae6498ca0bc0ab59a7189ab2d275e5857a201db19e10c7448"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ca3111b9b8af77c24d745d61ddb076769a5ff3a5e4454fc66ba604fcf15219a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2bed0d5eac86896d41427305dffc5aa9277f691cfa39aae84e38cdae87cb0af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "272cc7d2bc98ba69b3be92baa8794150f705a532f061b7439957f1b598f37354"
  end

  depends_on "go" => [:build, :no_linkage]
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
