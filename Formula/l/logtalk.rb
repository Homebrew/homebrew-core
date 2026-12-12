class Logtalk < Formula
  desc "Declarative object-oriented logic programming language"
  homepage "https://logtalk.org/"
  url "https://github.com/LogtalkDotOrg/logtalk3/archive/refs/tags/lgt31040stable.tar.gz"
  version "3.104.0"
  sha256 "ba338c2682f7deb6d06a8444e293472234762ec00213b7b1de019d97c6e40842"
  license "Apache-2.0"
  head "https://github.com/LogtalkDotOrg/logtalk3.git", branch: "master"

  livecheck do
    url "https://logtalk.org/download.html"
    regex(/Latest stable version:.*?v?(\d+(?:\.\d+)+)/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "05730e43b34b4fdf992df62e57faca131e49b85a39667ca402d5a6d884298078"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5c71daa4f6ded5c861a71c126977651868f45d6f94a76d7ed43ffacb4f7dff80"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f24b5fadf4fe760f00136fb0fe5f571ffb412c47fed66c64824c2b5f5cf2ae38"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a00ef27758025455dd7976fe76d4173c89a768750c5510deba2dd45934442c5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f65d50cdcbb53400a9c849917703a626b3e54d2f77f8f1182fdc211f0becbd8e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d5a26406a77152cc9f6f0a56ead9b7c9d44df577eaa0910bb15bdc8662361df0"
  end

  depends_on "gnu-prolog"

  deny_network_access!

  def install
    system "./scripts/install.sh", "-p", prefix

    # Resolve relative symlinks for env script
    bin.each_child do |f|
      next unless f.symlink?

      realpath = f.realpath
      f.unlink
      ln_s realpath, f
    end
    bin.env_script_all_files libexec/"bin", LOGTALKHOME: HOMEBREW_PREFIX/"share/logtalk",
                                            LOGTALKUSER: "${LOGTALKUSER:-$HOME/logtalk}"
  end

  def caveats
    <<~EOS
      Logtalk has been configured with the following environment variables:
        LOGTALKHOME=#{HOMEBREW_PREFIX}/share/logtalk
        LOGTALKUSER=$HOME/logtalk
    EOS
  end

  test do
    output = pipe_output("#{bin}/gplgt 2>&1", "logtalk_load(hello_world(loader)).")
    assert_match "Hello World!", output
    refute_match "LOGTALKUSER should be defined first", output
  end
end
