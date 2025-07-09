"""
 ******************************************************************************
 * @file        : log_manager.py
 * @brief       : Implementation of the log manager for the project.
 * @author      : Tom Tamisier <tom.tamisier@edu.hefr.ch>
 * @date        : 4. July 2025
 ******************************************************************************
 * @copyright   : Copyright (c) 2022 HEIA-FR / ISC
 *                Haute école d'ingénierie et d'architecture de Fribourg
 *                Informatique et Systèmes de Communication
 * @attention   : SPDX-License-Identifier: MIT OR Apache-2.0
 ******************************************************************************
 * @details     : This file has been written by the student with the help of 
 *                ChatGPT for debugging and good practices recommendations.
"""

import logging
import os


class LogManager:
    _instance = None
    _initialized = False
    
    def __new__(cls, filename="slam.log", level=logging.DEBUG, console_output=True):
        if cls._instance is None:
            cls._instance = super(LogManager, cls).__new__(cls)
        return cls._instance
    
    def __init__(self, filename="slam.log", level=logging.DEBUG, console_output=True):
        if not LogManager._initialized:
            self.logger = logging.getLogger(__name__)
            self.logger.setLevel(level)
            
            # Clear existing handlers to avoid duplicates
            self.logger.handlers.clear()
            
            # Create file handler only if filename is provided
            if filename is not None:
                try:
                    # Create logs directory if it doesn't exist
                    log_dir = os.path.dirname(filename)
                    if log_dir and not os.path.exists(log_dir):
                        os.makedirs(log_dir)
                        
                    file_handler = logging.FileHandler(filename, mode='a', encoding='utf-8')
                    file_handler.setLevel(level)
                    
                    # Create formatter and add it to the handler
                    formatter = logging.Formatter(
                        "{asctime} - {levelname} - {name} - {message}", 
                        style="{", 
                        datefmt="%Y-%m-%d %H:%M:%S"
                    )
                    file_handler.setFormatter(formatter)
                    
                    # Add the handler to the logger
                    self.logger.addHandler(file_handler)
                    
                except Exception as e:
                    print(f"Warning: Could not create file handler: {e}")
            
            # Add console handler if requested
            if console_output:
                console_handler = logging.StreamHandler()
                console_handler.setLevel(level)
                
                # Simpler formatter for console
                console_formatter = logging.Formatter(
                    "{levelname} - {message}", 
                    style="{"
                )
                console_handler.setFormatter(console_formatter)
                self.logger.addHandler(console_handler)
            
            # Prevent propagation to avoid duplicate logs
            self.logger.propagate = False
            LogManager._initialized = True

    def get_logger(self):
        return self.logger
    

# Create a global instance without a default log file
# The file will be configured by the SessionManager
log_manager = LogManager(filename=None, console_output=True)
logger = log_manager.get_logger()