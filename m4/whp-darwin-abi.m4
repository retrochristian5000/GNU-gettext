dnl Check the actual compiler ABI, not the architecture reported by uname.
dnl The GNU canonical Darwin host may be aarch64 even for an arm64e target.
dnl ptrauth_calls is the ABI feature; __PTRAUTH__ is an intrinsics/header
dnl capability macro and is not emitted by every Apple compiler revision.
AC_DEFUN([gt_DARWIN_ABI],
[
  gt_darwin_arm64e=no
  case "$host_os" in
    darwin*)
      gt_arm64e_requested=no
      case " $host_alias $CC $CFLAGS $CPPFLAGS $LDFLAGS " in
        *" -arch arm64e "* | *arm64e-apple-darwin* | *arm64e-apple-macosx*)
          gt_arm64e_requested=yes ;;
      esac
      case "$host_cpu" in
        arm64e) gt_arm64e_requested=yes ;;
      esac
      AC_MSG_CHECKING([whether the C compiler targets arm64e])
      AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[
#ifndef __arm64e__
# error not arm64e
#endif
        ]], [[]])], [gt_darwin_arm64e=yes], [gt_darwin_arm64e=no])
      AC_MSG_RESULT([$gt_darwin_arm64e])
      if test "$gt_arm64e_requested" = yes &&
         test "$gt_darwin_arm64e" != yes; then
        AC_MSG_ERROR([arm64e was requested but the C compiler targets a different ABI])
      fi
      if test "$gt_darwin_arm64e" = yes; then
        case " $LDFLAGS " in
          *" -arch arm64 "* | *" -arch x86_64 "* | \
          *aarch64-apple-darwin* | *arm64-apple-darwin* | *x86_64-apple-darwin*)
            AC_MSG_ERROR([linker target conflicts with the arm64e C ABI]) ;;
        esac
        AC_MSG_CHECKING([whether arm64e authenticates indirect C calls])
        AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[
#ifndef __has_feature
# define __has_feature(x) 0
#endif
#if !__has_feature(ptrauth_calls)
# error arm64e indirect calls require pointer authentication
#endif
          ]], [[]])], [gt_arm64e_calls=yes], [gt_arm64e_calls=no])
        AC_MSG_RESULT([$gt_arm64e_calls])
        if test "$gt_arm64e_calls" != yes; then
          AC_MSG_ERROR([arm64e requires a compiler with authenticated indirect calls])
        fi
      fi
      ;;
  esac
])

dnl libasprintf combines C implementation files and C++ wrappers in one
dnl library. When the C compiler selects arm64e, select the same C++ ABI
dnl unless the caller has explicitly requested a conflicting target.
AC_DEFUN([gt_DARWIN_CXX_ABI],
[
  case "$host_os" in
    darwin*)
      AC_LANG_PUSH([C++])
      if test "$gt_darwin_arm64e" = yes; then
        AC_MSG_CHECKING([whether the C++ compiler targets arm64e])
        AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[
#ifndef __arm64e__
# error not arm64e
#endif
          ]], [[]])], [gt_cxx_arm64e=yes], [gt_cxx_arm64e=no])
        AC_MSG_RESULT([$gt_cxx_arm64e])
        if test "$gt_cxx_arm64e" != yes; then
          case " $CXX $CPPFLAGS $CXXFLAGS " in
            *" -arch "* | *" -target "* | *" --target="* | *" --target "*)
              AC_MSG_ERROR([C++ compiler target conflicts with the arm64e C ABI]) ;;
          esac
          CXXFLAGS="$CXXFLAGS -arch arm64e"
        fi
        AC_MSG_CHECKING([whether C++ uses the authenticated arm64e ABI])
        AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[
#ifndef __has_feature
# define __has_feature(x) 0
#endif
#if !defined(__arm64e__) || !__has_feature(ptrauth_calls)
# error incompatible C++ ABI
#endif
          ]], [[]])], [gt_cxx_arm64e=yes], [gt_cxx_arm64e=no])
        AC_MSG_RESULT([$gt_cxx_arm64e])
        if test "$gt_cxx_arm64e" != yes; then
          AC_MSG_ERROR([C++ compiler cannot use the authenticated arm64e C ABI])
        fi
      else
        AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[
#ifndef __arm64e__
# error not arm64e
#endif
          ]], [[]])],
          [AC_MSG_ERROR([arm64e C++ compiler conflicts with the non-arm64e C ABI])])
      fi
      AC_LANG_POP([C++])
      ;;
  esac
])
