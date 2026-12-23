class Zero < Formula
  desc "Terminal coding agent you own"
  homepage "https://zero.twigpine.com/"
  url "https://github.com/Twigpine/zero/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "b5d373c11a7f6a122b8a975218e8b28bf81a11e8d273be6897b749bbd6f0f0c0"
  license "MIT"
  head "https://github.com/Twigpine/zero.git", branch: "main"

  bottle do
    manifest_sha256 "136f80ac6422793e456f24eef618959dd6a3477a805ceba623d5ecbbe36916ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9e030a64b4df053e34933b33bad2b63667ef284d9c72a96a86b9f128f0eaef5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e030a64b4df053e34933b33bad2b63667ef284d9c72a96a86b9f128f0eaef5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9e030a64b4df053e34933b33bad2b63667ef284d9c72a96a86b9f128f0eaef5d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f09507910c95448fc6772dd087cea6cf85b8b91861859e42b8dc32492f381ff"
    sha256 cellar: :any,                 x86_64_linux:      "5f39678e9e14b2c7458d2c81ac1c59eeeaaafef7f478bb63e655535b823f5c81"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/Twigpine/zero/internal/cli.version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/zero"
  end

  test do
    (testpath/"cmd").mkpath
    (testpath/"cmd/main.go").write <<~GO
      package main

      func main() {}
    GO

    assert_match version.to_s, shell_output("#{bin}/zero --version")

    output = shell_output("#{bin}/zero repo-map --max-files 3 --max-depth 2")
    assert_match "Repo map", output
    assert_match "cmd/main.go", output
  end
end
