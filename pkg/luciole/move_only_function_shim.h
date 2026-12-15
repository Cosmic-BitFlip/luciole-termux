#pragma once
#if defined(__cplusplus) && __cplusplus >= 202302L
#include <functional>
#include <memory>
#include <type_traits>
#include <utility>
#include <version>
#ifndef __cpp_lib_move_only_function
namespace std {
template <class Sig> class move_only_function;
template <class R, class... A>
class move_only_function<R(A...)> {
  struct B { virtual ~B() = default; virtual R call(A... a) = 0; };
  template <class F> struct M final : B {
    F f;
    explicit M(F&& x) : f(std::move(x)) {}
    R call(A... a) override { return std::invoke(f, std::forward<A>(a)...); }
  };
  unique_ptr<B> p_;
 public:
  move_only_function() noexcept = default;
  move_only_function(nullptr_t) noexcept {}
  move_only_function(move_only_function&&) noexcept = default;
  move_only_function& operator=(move_only_function&&) noexcept = default;
  template <class F, class = enable_if_t<!is_same_v<remove_cvref_t<F>, move_only_function>>>
  move_only_function(F&& f) : p_(make_unique<M<remove_cvref_t<F>>>(remove_cvref_t<F>(std::forward<F>(f)))) {}
  explicit operator bool() const noexcept { return p_ != nullptr; }
  R operator()(A... a) { return p_->call(std::forward<A>(a)...); }
  friend bool operator==(const move_only_function& f, nullptr_t) noexcept { return !f.p_; }
};
}
#endif
#endif
