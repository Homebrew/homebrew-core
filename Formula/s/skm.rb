class Skm < Formula
  desc "Simple and powerful SSH keys manager"
  homepage "https://timothyye.github.io/skm"
  url "https://github.com/TimothyYe/skm/archive/refs/tags/v0.9.5.tar.gz"
  sha256 "400d5ca7a0e4beb827aadc30f06ca5cda14ddc48bba1da9d92e87a1bf46c222f"
  license "MIT"
  head "https://github.com/TimothyYe/skm.git", branch: "master"

  bottle do
    manifest_sha256 "d9766a9cd8c04798a6e9c65e761933b59b0d2e54109e4310891396061c0c23f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1eb6c9333e3bb98c14e35ef6dff326e0aa0671df60a6d57f758b868ac69a52d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1eb6c9333e3bb98c14e35ef6dff326e0aa0671df60a6d57f758b868ac69a52d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1eb6c9333e3bb98c14e35ef6dff326e0aa0671df60a6d57f758b868ac69a52d7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1730e5f10aa87c7478537c04271a3da7754bc98d09a852341f814dd1442076fa"
    sha256 cellar: :any,                 x86_64_linux:      "67f3ddf0ebd010e7808a97b1be10e423e007f370c9dd6c85b7a05f465e1f5068"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "./cmd/skm"
    generate_completions_from_executable(bin/"skm", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skm --version")

    store = testpath/"store"
    ssh = testpath/"ssh"
    ssh.mkpath
    output = shell_output("#{bin}/skm --store-path #{store} --ssh-path #{ssh} init")
    assert_match "SSH key store initialized", output
    assert_predicate store, :directory?
  end
end
