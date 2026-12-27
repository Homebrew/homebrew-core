class Skm < Formula
  desc "Simple and powerful SSH keys manager"
  homepage "https://timothyye.github.io/skm"
  url "https://github.com/TimothyYe/skm/archive/refs/tags/v0.9.5.tar.gz"
  sha256 "400d5ca7a0e4beb827aadc30f06ca5cda14ddc48bba1da9d92e87a1bf46c222f"
  license "MIT"
  head "https://github.com/TimothyYe/skm.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "5150c21bc98d2f03c3ed88474d8c30e736977ce7240c2c0b1552d15c36b4ae35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1dbfeec9bf9ca95588f465da396e00a36aed0e678d6e5b0972f5fc616dfd2039"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1dbfeec9bf9ca95588f465da396e00a36aed0e678d6e5b0972f5fc616dfd2039"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1dbfeec9bf9ca95588f465da396e00a36aed0e678d6e5b0972f5fc616dfd2039"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8c24d4b196eeae481c72a6a06e55ce7b27aed64e38a44ae55fa309d7197c1431"
    sha256 cellar: :any,                 x86_64_linux:      "5da3a7ec7430d631d645a0b890e8ab976966283b8d2acc4e0e723e743240e12c"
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
