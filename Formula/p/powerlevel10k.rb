class Powerlevel10k < Formula
  desc "Theme for zsh"
  homepage "https://github.com/romkatv/powerlevel10k"
  url "https://github.com/romkatv/powerlevel10k/archive/refs/tags/v1.21.0.tar.gz"
  sha256 "352e277a60dbdda0a2005758b0c20b35e04a315b98f06bb8a75ef649e9b8c881"
  license all_of: [
    "MIT",
    "GPL-3.0-or-later", # gitstatus
    "GPL-2.0-only" => { with: "GCC-exception-2.0" }, # libgit2
  ]
  head "https://github.com/romkatv/powerlevel10k.git", branch: "master"

  bottle do
    manifest_sha256 "01c601dc62c61d63b707b20ffbbb773db4406ee18eadae4de7ab40b63df03bcb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cdfa907888474e9ecdeb2ac2d07ff0f5f078da4e2eedc9740578f67bb96b27e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cdfa907888474e9ecdeb2ac2d07ff0f5f078da4e2eedc9740578f67bb96b27e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cdfa907888474e9ecdeb2ac2d07ff0f5f078da4e2eedc9740578f67bb96b27e7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c932c025b22888e5892aeb53391e2d64a6628d770aabf706d2bd77c310cf0420"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1232f98c8e6314264b00042e24969ea584c508ed563da5c94a5eefd5b29965bb"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  uses_from_macos "zsh" => :test

  on_linux do
    depends_on "pcre2"
    depends_on "zlib-ng-compat"
  end

  # gitstatus uses a libgit2 fork with unofficial API changes
  resource "libgit2" do
    url "https://github.com/romkatv/libgit2/archive/refs/tags/tag-2ecf33948a4df9ef45a66c68b8ef24a5e60eaac6.tar.gz"
    version "2ecf33948a4df9ef45a66c68b8ef24a5e60eaac6"
    sha256 "4ce11d71ee576dbbc410b9fa33a9642809cc1fa687b315f7c23eeb825b251e93"

    livecheck do
      url "https://raw.githubusercontent.com/romkatv/powerlevel10k/refs/tags/v#{LATEST_VERSION}/gitstatus/build.info"
      regex(/^libgit2_version=["']?tag-(\h+)["']?$/i)
    end
  end

  deny_network_access!

  def install
    system "make", "zwc"

    resource("libgit2").stage do
      # Remove bundled libraries
      rm_r(Dir["deps/*"] - ["deps/http-parser"])

      # Upstream args with some bundled libraries removed (USE_BUNDLED_ZLIB, REGEX_BACKEND)
      # https://github.com/romkatv/powerlevel10k/blob/v1.21.0/gitstatus/build#L383-L397
      args = %w[
        -DZERO_NSEC=ON
        -DTHREADSAFE=ON
        -DUSE_BUNDLED_ZLIB=OFF
        -DUSE_HTTP_PARSER=builtin
        -DUSE_SSH=OFF
        -DUSE_HTTPS=OFF
        -DBUILD_CLAR=OFF
        -DUSE_GSSAPI=OFF
        -DUSE_NTLMCLIENT=OFF
        -DBUILD_SHARED_LIBS=OFF
      ]
      if OS.linux?
        args << "-DENABLE_REPRODUCIBLE_BUILDS=ON"
        args << "-DREGEX_BACKEND=pcre2"
      end

      staging_prefix = Pathname.pwd/"stage"
      system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args(install_prefix: staging_prefix)
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"

      # Based on https://github.com/romkatv/powerlevel10k/blob/v1.21.0/gitstatus/build#L401-L411
      ENV.prepend_path "PKG_CONFIG_PATH", staging_prefix/"lib/pkgconfig"
      ENV.append "CXXFLAGS", "-I#{staging_prefix}/include -DGITSTATUS_ZERO_NSEC -D_GNU_SOURCE -D_GLIBCXX_ASSERTIONS"
      ENV.append "LDFLAGS", Utils.safe_popen_read("pkgconf", "--libs", "--static", "libgit2").strip
      system "make", "-C", buildpath/"gitstatus", "OBJDIR=#{Pathname.pwd}/gitstatus"
      system "strip", buildpath/"gitstatus/usrbin/gitstatusd"
    end

    pkgshare.install Dir["*"]
  end

  def caveats
    <<~EOS
      To activate this theme, add the following at the end of your .zshrc:

        source #{HOMEBREW_PREFIX}/share/powerlevel10k/powerlevel10k.zsh-theme

      You will also need to restart your terminal for this change to take effect.
    EOS
  end

  test do
    output = shell_output("zsh -fc '. #{pkgshare}/powerlevel10k.zsh-theme && (( ${+P9K_SSH} )) && echo SUCCESS'")
    assert_match "SUCCESS", output

    # https://github.com/romkatv/powerlevel10k/blob/v1.21.0/gitstatus/build#L413-L440
    mkdir "repo" do
      system "git", "init", "--initial-branch=master"
      system "git", "commit", "--allow-empty", "--author=test <test@example.net>", "-m", "Initial commit"
    end
    gitstatusd = pkgshare/"gitstatus/usrbin/gitstatusd"
    assert_match %r{hello.*1.*/repo.*master}, pipe_output(gitstatusd, "hello\037#{testpath}/repo\036", 0)
    assert_match(/hello.*0/, pipe_output(gitstatusd, "hello\037\036", 0))
  end
end
