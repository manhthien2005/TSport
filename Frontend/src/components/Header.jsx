import React, { useState, useEffect, useRef } from 'react';
import '../styles/Header.css';
import '../styles/LoginDropdown.css';

function Header() {
  const cartItemCount = 3;
  const wishlistCount = 5;
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const [isScrolled, setIsScrolled] = useState(false);
  const [isClosing, setIsClosing] = useState(false);
  
  // Login dropdown states
  const [isLoginDropdownOpen, setIsLoginDropdownOpen] = useState(false);
  const [isLoggedIn, setIsLoggedIn] = useState(false); // This will be connected to your auth system later
  const [user, setUser] = useState(null); // User data when logged in
  const dropdownRef = useRef(null);

  // Theo dõi scroll để thay đổi header
  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 100);
    };

    window.addEventListener('scroll', handleScroll);
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  const toggleMobileMenu = () => {
    if (isMobileMenuOpen) {
      // Bắt đầu animation đóng
      setIsClosing(true);
      document.body.classList.remove('menu-open'); // Remove body class
      setTimeout(() => {
        setIsMobileMenuOpen(false);
        setIsClosing(false);
      }, 400);
    } else {
      setIsMobileMenuOpen(true);
      document.body.classList.add('menu-open'); // Add body class
    }
  };

  // Đóng menu khi click outside
  const closeMobileMenu = () => {
    if (isMobileMenuOpen) {
      setIsClosing(true);
      document.body.classList.remove('menu-open'); // Remove body class
      setTimeout(() => {
        setIsMobileMenuOpen(false);
        setIsClosing(false);
      }, 400);
    }
  };

  // Cleanup when component unmounts
  useEffect(() => {
    return () => {
      document.body.classList.remove('menu-open');
    };
  }, []);

  // Handle login dropdown
  const toggleLoginDropdown = () => {
    setIsLoginDropdownOpen(!isLoginDropdownOpen);
  };

  // Close dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setIsLoginDropdownOpen(false);
      }
    };

    document.addEventListener('mousedown', handleClickOutside);
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
    };
  }, []);

  // Handle mobile login click
  const handleMobileLoginClick = () => {
    if (isLoggedIn) {
      // Navigate to profile page (you'll implement this later)
      console.log('Navigate to profile');
    } else {
      // Navigate to login page (you'll implement this later)
      console.log('Navigate to login');
    }
    closeMobileMenu();
  };

  // Simulate user data for demo (remove when you connect real auth)
  useEffect(() => {
    // Simulate logged in user for demo - uncomment to test logged in state
    // setIsLoggedIn(true);
    // setUser({ name: 'John Doe', email: 'john@example.com' });
  }, []);

  // Demo function to toggle login state (remove when you connect real auth)
  const toggleLoginState = () => {
    if (isLoggedIn) {
      setIsLoggedIn(false);
      setUser(null);
    } else {
      setIsLoggedIn(true);
      setUser({ name: 'John Doe', email: 'john@example.com' });
    }
    setIsLoginDropdownOpen(false);
  };

  return (
    <>
      <header className={`glass-header ${isScrolled ? 'scrolled' : ''}`}>
        <div className="header-logo">
          <a href="/">
            <span className="logo-text">TSport</span>
          </a>
        </div>
        
        {/* Desktop Navigation */}
        <nav className="header-nav desktop-nav">
          <ul>
            <li><a href="/" className="liquid-link">Home</a></li>
            <li><a href="/male" className="liquid-link">Male</a></li>
            <li><a href="/female" className="liquid-link">Female</a></li>
            <li><a href="/brand" className="liquid-link">Brand</a></li>
            <li><a href="/sale" className="liquid-link">Sale</a></li>
          </ul>
        </nav>
        
        {/* Desktop Actions */}
        <div className="header-actions desktop-actions">
          {/* Desktop Login Button with Dropdown */}
          <div className={`login-dropdown-container ${isLoginDropdownOpen ? 'active' : ''}`} ref={dropdownRef}>
            <button 
              className="glass-btn login-btn" 
              title={isLoggedIn ? 'Account' : 'Login'}
              onClick={toggleLoginDropdown}
            >
              <i className={isLoggedIn ? "fa fa-user-circle" : "fa fa-user"}></i>
            </button>

            {/* Login Dropdown */}
            <div className={`login-dropdown ${isLoginDropdownOpen ? 'active' : ''}`}>
              {!isLoggedIn ? (
                // Not logged in - show Login/Sign Up
                <>
                  <div className="dropdown-item">
                    <a href="/login" className="dropdown-link">
                      <i className="fa fa-sign-in-alt"></i>
                      <span>Login</span>
                    </a>
                  </div>
                  <div className="dropdown-divider"></div>
                  <div className="dropdown-item">
                    <a href="/signup" className="dropdown-link">
                      <i className="fa fa-user-plus"></i>
                      <span>Sign Up</span>
                    </a>
                  </div>
                  {/* Demo button to test login state - remove when connecting real auth */}
                  <div className="dropdown-divider"></div>
                  <div className="dropdown-item">
                    <button className="dropdown-link" onClick={toggleLoginState}>
                      <i className="fa fa-vial"></i>
                      <span>Demo Login</span>
                    </button>
                  </div>
                </>
              ) : (
                // Logged in - show Profile/Logout
                <>
                  <div className="dropdown-header">
                    <div className="user-info">
                      <div className="user-avatar">
                        <i className="fa fa-user-circle"></i>
                      </div>
                      <div className="user-details">
                        <span className="user-name">{user?.name}</span>
                        <span className="user-email">{user?.email}</span>
                      </div>
                    </div>
                  </div>
                  <div className="dropdown-divider"></div>
                  <div className="dropdown-item">
                    <a href="/profile" className="dropdown-link">
                      <i className="fa fa-user-cog"></i>
                      <span>Profile</span>
                    </a>
                  </div>
                  <div className="dropdown-item">
                    <a href="/orders" className="dropdown-link">
                      <i className="fa fa-shopping-bag"></i>
                      <span>My Orders</span>
                    </a>
                  </div>
                  <div className="dropdown-divider"></div>
                  <div className="dropdown-item">
                    <button 
                      className="dropdown-link logout-btn" 
                      onClick={toggleLoginState}
                    >
                      <i className="fa fa-sign-out-alt"></i>
                      <span>Logout</span>
                    </button>
                  </div>
                </>
              )}
            </div>
          </div>
          
          <div className="cart-button-container">
            <button className="glass-btn cart-btn" title="Shopping Cart">
              <i className="fa fa-shopping-cart"></i>
            </button>
            {cartItemCount > 0 && (
              <span className="cart-count">{cartItemCount}</span>
            )}
          </div>
          
          <div className="wishlist-button-container">
            <button className="glass-btn wishlist-btn" title="Wishlist">
              <i className="fa fa-heart"></i>
            </button>
            {wishlistCount > 0 && (
              <span className="wishlist-count">{wishlistCount}</span>
            )}
          </div>
        </div>

        {/* Mobile Menu Toggle - FIXED VERSION */}
        <button 
          className="mobile-menu-toggle" 
          onClick={toggleMobileMenu}
          aria-label="Toggle mobile menu"
        >
          <div className={`hamburger-icon ${isMobileMenuOpen ? 'open' : ''}`}>
            <span></span>
            <span></span>
            <span></span>
          </div>
        </button>
      </header>

      {/* Mobile Menu Backdrop */}
      <div 
        className={`mobile-menu-backdrop ${isMobileMenuOpen ? 'active' : ''}`}
        onClick={closeMobileMenu}
      ></div>

      {/* Mobile Menu - Slide from Right */}
      <nav className={`mobile-menu ${isMobileMenuOpen ? 'active' : ''} ${isClosing ? 'closing' : ''}`}>
        <div className="mobile-menu-content">
          {/* Mobile Navigation Links */}
          <ul className="mobile-nav-links">
            <li><a href="/" onClick={closeMobileMenu}>Home</a></li>
            <li><a href="/male" onClick={closeMobileMenu}>Male</a></li>
            <li><a href="/female" onClick={closeMobileMenu}>Female</a></li>
            <li><a href="/brand" onClick={closeMobileMenu}>Brand</a></li>
            <li><a href="/sale" onClick={closeMobileMenu}>Sale</a></li>
          </ul>
          
          {/* Mobile Actions */}
          <div className="mobile-actions">
            <button 
              className="glass-btn login-btn" 
              title={isLoggedIn ? 'Account' : 'Login'}
              onClick={handleMobileLoginClick}
            >
              <i className={isLoggedIn ? "fa fa-user-circle" : "fa fa-user"}></i>
              <span className="mobile-text">
                {isLoggedIn ? (user?.name.split(' ')[0] || 'Account') : 'Login'}
              </span>
            </button>
            
            <div className="cart-button-container">
              <button className="glass-btn cart-btn" title="Shopping Cart">
                <i className="fa fa-shopping-cart"></i>
                <span className="mobile-text">Cart</span>
              </button>
              {cartItemCount > 0 && (
                <span className="cart-count">{cartItemCount}</span>
              )}
            </div>
            
            <div className="wishlist-button-container">
              <button className="glass-btn wishlist-btn" title="Wishlist">
                <i className="fa fa-heart"></i>
                <span className="mobile-text">Wishlist</span>
              </button>
              {wishlistCount > 0 && (
                <span className="wishlist-count">{wishlistCount}</span>
              )}
            </div>
          </div>
        </div>
      </nav>
    </>
  );
}

export default Header;