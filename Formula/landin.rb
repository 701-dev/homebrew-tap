# Landin's formula in the tap 701-dev/tap:
#   brew install 701-dev/tap/landin
# scripts/bump-landin.py points it at a release.
class Landin < Formula
  desc "Compiler for the Landin systems programming language"
  homepage "https://www.701.dev/"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :tahoe

    on_arm do
      url "https://github.com/701-dev/Landin/releases/download/v0.2.12/landin-0.2.12-aarch64-darwin.tar.gz"
      sha256 "ae9a1c1df16958bf954e6a3ee4baad7d6df4220cd189611e5beac35f80fce694"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/701-dev/Landin/releases/download/v0.2.12/landin-0.2.12-aarch64-linux.tar.gz"
      sha256 "c15fed5720a3d17ccfc7ae1a20b97cb8707827922bccdc1fdd744118fc6b5ebc"
    end
    on_intel do
      url "https://github.com/701-dev/Landin/releases/download/v0.2.12/landin-0.2.12-x86_64-linux.tar.gz"
      sha256 "b61d06fcfbe5e4f97bd1b8e09a41a2594615ef179e26b5f272ee04d8953a3e77"
    end
  end

  def install
    # The archive is the install tree: refine finds lib/landin beside the
    # bin/ its executable is in, also when started through a symlink.
    prefix.install Dir["*"]
  end

  def caveats
    on_linux do
      <<~EOS
        refine links programs through the system's GCC driver. If none is
        installed, refine names the drivers it looked for.
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/refine version")
    # refine finds its split commands in libexec/landin through its own
    # resolved path, which Homebrew does not link into the prefix.
    assert_match "usage: refine svd", shell_output("#{bin}/refine svd --help")
    (testpath/"main.ldn").write <<~LANDIN
      import core/io
      import hosted/blocking

      public main: () -> (code: i32) =
          host := blocking.new()
          io.write(host, io.out(host), "Hello, world!\\n") else none
          code = 0
      end main
    LANDIN
    assert_equal "Hello, world!\n", shell_output("#{bin}/refine run main.ldn")
  end
end
