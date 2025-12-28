import React, { useEffect } from 'react';

function ErrorMessage({ message, onClose }) {
  useEffect(() => {
    const timer = setTimeout(onClose, 5000);
    return () => clearTimeout(timer);
  }, [onClose]);

  return (
    <div className="bg-red-50 border-l-4 border-red-600 p-4 fade-in">
      <div className="flex items-start justify-between">
        <div className="flex items-start">
          <div className="text-red-600 text-xl mr-3">⚠️</div>
          <div>
            <p className="font-semibold text-red-800">Error</p>
            <p className="text-red-700 text-sm mt-1">{message}</p>
          </div>
        </div>
        <button
          onClick={onClose}
          className="text-red-600 hover:text-red-800 transition text-xl leading-none"
        >
          ✕
        </button>
      </div>
    </div>
  );
}

export default ErrorMessage;
